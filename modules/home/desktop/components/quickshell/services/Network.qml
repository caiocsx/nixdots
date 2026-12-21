pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking as NM
import qs.state

Singleton {
    id: root

    readonly property var devices: NM.Networking.devices.values
    readonly property var wifi: preferredDevice(NM.DeviceType.Wifi)
    readonly property var ethernet: preferredDevice(NM.DeviceType.Wired)
    readonly property bool hasWifi: !!wifi
    readonly property bool enabled: NM.Networking.wifiEnabled
    readonly property string ethDevice: ethernet?.name ?? ""
    readonly property bool ethConnected: !!ethernet?.connected
    readonly property string ethSpeed: {
        const speed = ethernet?.linkSpeed ?? 0;
        return speed > 0 ? (speed >= 1000 ? speed / 1000 + " Gb/s" : speed + " Mb/s") : "";
    }
    readonly property var networks: enabled && wifi ? wifi.networks.values.filter(n => n.name) : []
    readonly property var activeNetwork: networks.find(n => n.connected) ?? null
    readonly property string ssid: activeNetwork?.name ?? ""
    readonly property int wifiSignal: Math.round((activeNetwork?.signalStrength ?? 0) * 100)
    readonly property bool online: ethConnected || !!activeNetwork
    readonly property var knownNetworks: networks.filter(n => n.connected || (n.known && n.name !== retrySsid))
    readonly property var otherNetworks: networks.filter(n => !n.connected && (!n.known || n.name === retrySsid))
    readonly property bool popupOpen: PopupState.open && PopupState.kind === "network"
    property string error: ""

    function preferredDevice(type) {
        const candidates = devices.filter(d => d.type === type);
        return candidates.find(d => d.connected) ?? candidates[0] ?? null;
    }

    function secure(n) {
        return n.security !== NM.WifiSecurityType.Open && n.security !== NM.WifiSecurityType.Owe;
    }

    property bool powerTarget: false
    readonly property bool desiredState: powerDeadline.running ? powerTarget : enabled
    readonly property bool busy: powerDeadline.running || !!forgetting
    readonly property bool scanning: scanTimer.running || !!wifi?.scannerEnabled
    property var scanner: null

    function toggle() {
        if (busy || connecting || !wifi)
            return;
        if (!enabled && !NM.Networking.wifiHardwareEnabled) {
            error = "Wi-Fi is blocked by the hardware switch.";
            return;
        }
        error = "";
        powerTarget = !enabled;
        powerDeadline.restart();
        NM.Networking.wifiEnabled = powerTarget;
    }

    onEnabledChanged: {
        if (enabled === powerTarget)
            powerDeadline.stop();
        if (!enabled)
            stopScan();
        else if (popupOpen)
            scan();
    }

    Timer {
        id: powerDeadline
        interval: 6000
        onTriggered: root.error = "Could not change Wi-Fi state."
    }

    function scan() {
        if (!popupOpen || !enabled || !wifi || scanning)
            return;
        scanner = wifi;
        scanner.scannerEnabled = true;
        scanTimer.restart();
    }

    function stopScan() {
        scanTimer.stop();
        if (scanner)
            scanner.scannerEnabled = false;
        scanner = null;
    }

    onPopupOpenChanged: if (!popupOpen) {
        stopScan();
        clearConnectError();
        retrySsid = "";
    }
    Component.onDestruction: stopScan()
    onWifiChanged: if (popupOpen) {
        stopScan();
        scan();
    }

    Timer {
        id: scanTimer
        interval: 10000
        onTriggered: root.stopScan()
    }

    property string connecting: ""
    property var target: null
    property bool disconnecting: false
    property bool usingPassword: false
    property string retrySsid: ""
    property string connectErrorSsid: ""
    property string connectError: ""

    function clearConnectError(name) {
        if (!name || name === connectErrorSsid) {
            connectErrorSsid = "";
            connectError = "";
        }
    }

    function connect(n, password) {
        if (!n || busy || connecting)
            return;
        const needsPassword = secure(n) && (!n.known || retrySsid === n.name);
        if (needsPassword && !password) {
            error = "Enter the Wi-Fi password to connect.";
            return;
        }
        error = "";
        clearConnectError();
        disconnecting = false;
        usingPassword = needsPassword;
        connecting = n.name;
        target = n;
        connectionDeadline.restart();
        if (needsPassword)
            n.connectWithPsk(password);
        else if (n.known && n.nmSettings.length)
            n.connectWithSettings(n.nmSettings[0]);
        else
            n.connect();
    }

    function disconnect() {
        if (!activeNetwork || connecting || busy)
            return;
        error = "";
        disconnecting = true;
        usingPassword = false;
        connecting = ssid;
        target = activeNetwork;
        connectionDeadline.restart();
        target.disconnect();
    }

    function finish(message) {
        connectionDeadline.stop();
        if (message && usingPassword && popupOpen) {
            // Keep the retry form accessible without deleting saved profiles.
            retrySsid = connecting;
            connectErrorSsid = connecting;
            connectError = message;
        } else {
            error = message;
            if (!message)
                retrySsid = "";
        }
        target = null;
        connecting = "";
    }

    onTargetChanged: if (!target && connecting && connectionDeadline.running)
        finish(disconnecting ? "" : "Network out of range.")

    Connections {
        target: root.target
        function onConnectedChanged() {
            if (root.target && root.target.connected !== root.disconnecting)
                root.finish("");
        }
        function onConnectionFailed(reason) {
            if (reason === NM.ConnectionFailReason.WifiNetworkLost)
                root.finish("Network out of range.");
            else if (reason === NM.ConnectionFailReason.NoSecrets || reason === NM.ConnectionFailReason.WifiAuthTimeout) {
                if (root.target && root.secure(root.target))
                    root.usingPassword = true;
                root.finish("Authentication failed.");
            } else
                root.finish("Connection failed.");
        }
    }

    Timer {
        id: connectionDeadline
        interval: 30000
        onTriggered: root.finish("Connection timed out.")
    }

    property string forgetting: ""
    readonly property bool profileExists: !!forgetting && networks.some(n => n.nmSettings.some(s => s.uuid === forgetting))
    onProfileExistsChanged: if (!profileExists) Qt.callLater(confirmRemoval)

    function confirmRemoval() {
        if (forgetting && !profileExists) {
            forgetDeadline.stop();
            forgetting = "";
        }
    }

    function forget(n) {
        if (!n || busy || connecting)
            return;
        const profile = n.nmSettings[0];
        if (!profile?.uuid) {
            error = "No saved profile found.";
            return;
        }
        error = "";
        forgetting = profile.uuid;
        forgetDeadline.restart();
        profile.forget();
        Qt.callLater(confirmRemoval);
    }

    Timer {
        id: forgetDeadline
        interval: 6000
        onTriggered: {
            root.forgetting = "";
            root.error = "Could not remove the saved profile.";
        }
    }

    function formatRate(bps) {
        if (bps < 1024)
            return Math.round(bps) + " B/s";
        if (bps < 1024 * 1024)
            return (bps / 1024).toFixed(1) + " KB/s";
        return (bps / (1024 * 1024)).toFixed(1) + " MB/s";
    }
    function formatBytes(bytes) {
        if (bytes < 1024)
            return Math.round(bytes) + " B";
        if (bytes < 1024 * 1024)
            return (bytes / 1024).toFixed(1) + " KB";
        if (bytes < 1024 * 1024 * 1024)
            return (bytes / (1024 * 1024)).toFixed(1) + " MB";
        return (bytes / (1024 * 1024 * 1024)).toFixed(2) + " GB";
    }

    readonly property string trafficDevice: ethConnected ? ethDevice : (activeNetwork ? wifi.name : "")
    property real rxRateBps: 0
    property real txRateBps: 0
    property real totalRxBytes: 0
    property real totalTxBytes: 0
    property double lastSample: 0

    function sample(text) {
        const line = text.split("\n").find(row => row.split(":")[0].trim() === trafficDevice);
        if (!line || !popupOpen || !trafficDevice)
            return;
        const fields = line.slice(line.indexOf(":") + 1).trim().split(/\s+/);
        const rx = Number(fields[0]), tx = Number(fields[8]);
        const now = Date.now();
        const seconds = (now - lastSample) / 1000;
        rxRateBps = lastSample && seconds > 0 ? Math.max(0, (rx - totalRxBytes) / seconds) : 0;
        txRateBps = lastSample && seconds > 0 ? Math.max(0, (tx - totalTxBytes) / seconds) : 0;
        totalRxBytes = rx;
        totalTxBytes = tx;
        lastSample = now;
    }

    onTrafficDeviceChanged: {
        lastSample = 0;
        totalRxBytes = 0;
        totalTxBytes = 0;
        rxRateBps = 0;
        txRateBps = 0;
        if (popupOpen && trafficDevice)
            counters.reload();
    }

    FileView {
        id: counters
        path: "/proc/net/dev"
        onLoaded: root.sample(text())
    }

    Timer {
        interval: 3000
        repeat: true
        running: root.popupOpen && !!root.trafficDevice
        triggeredOnStart: true
        onRunningChanged: if (!running) root.lastSample = 0
        onTriggered: counters.reload()
    }
}
