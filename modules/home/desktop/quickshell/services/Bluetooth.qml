pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth as Bluez
import qs.config

Singleton {
    id: root

    readonly property var adapter: Bluez.Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property int powerState: adapter?.state ?? -1
    readonly property bool powered: powerState === Bluez.BluetoothAdapterState.Enabled
    readonly property bool busy: powerDeadline.running || unblock.running || powerState === Bluez.BluetoothAdapterState.Enabling || powerState === Bluez.BluetoothAdapterState.Disabling
    readonly property bool desiredState: powerDeadline.running ? powerTarget : (powered || powerState === Bluez.BluetoothAdapterState.Enabling)
    property bool powerTarget: false
    property string error: ""
    property bool monitoring: false
    readonly property bool scanning: !!adapter?.discovering || scanTimer.running

    readonly property var devices: (adapter?.devices.values ?? []).map(d => ({
                node: d,
                mac: d.address,
                name: d.name || d.deviceName || d.address,
                connected: d.connected,
                paired: d.paired,
                battery: d.batteryAvailable ? String(Math.round(d.battery * 100)) : ""
            })).sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))
    readonly property var pairedDevices: devices.filter(d => d.paired || d.connected)
    readonly property var nearbyDevices: devices.filter(d => !d.paired && !d.connected)
    readonly property string device: powered ? devices.find(d => d.connected)?.name ?? "" : ""

    property int powerAttempts: 0

    function toggle() {
        if (!available || busy || pending || pairProc.running)
            return;
        error = "";
        powerTarget = !powered;
        powerAttempts = 0;
        powerDeadline.restart();
        if (powerTarget && powerState === Bluez.BluetoothAdapterState.Blocked) {
            unblock.running = true;
        } else if (!powerTarget && scanner) {
            stopScan();
            settle.restart();
        } else {
            requestPower();
        }
    }

    function requestPower() {
        if (!adapter || !powerDeadline.running || unblock.running || powerAttempts >= 2)
            return;
        // Never submit another Powered write while BlueZ is transitioning.
        const from = powerTarget ? Bluez.BluetoothAdapterState.Disabled : Bluez.BluetoothAdapterState.Enabled;
        if (powerState !== from)
            return;
        powerAttempts++;
        retry.restart();
        adapter.enabled = powerTarget;
    }

    function endPowerRequest(message) {
        settle.stop();
        retry.stop();
        powerDeadline.stop();
        error = message;
    }

    onPowerStateChanged: {
        const state = powerState;
        const enabled = state === Bluez.BluetoothAdapterState.Enabled;
        const disabled = state === Bluez.BluetoothAdapterState.Disabled || state === Bluez.BluetoothAdapterState.Blocked;
        if (powerDeadline.running) {
            if (powerTarget ? enabled : disabled)
                endPowerRequest("");
            else if (!unblock.running && (enabled || state === Bluez.BluetoothAdapterState.Disabled))
                settle.restart();
        }
        if (!enabled)
            stopScan();
        else if (monitoring && !powerDeadline.running)
            Qt.callLater(scan);
    }

    Process {
        id: unblock
        command: [Config.rfkill, "unblock", "bluetooth"]
        onExited: code => {
            if (!powerDeadline.running)
                return;
            if (code !== 0)
                root.endPowerRequest("Could not unblock Bluetooth.");
            else
                // BlueZ may power up automatically after rfkill releases the adapter.
                settle.restart();
        }
    }

    Timer {
        id: settle
        interval: 450
        onTriggered: root.requestPower()
    }

    Timer {
        id: retry
        interval: 1500
        onTriggered: root.requestPower()
    }

    Timer {
        id: powerDeadline
        interval: 6000
        onTriggered: root.endPowerRequest("Could not change Bluetooth power.")
    }

    property var scanner: null

    function scan() {
        if (!adapter || !powered || powerDeadline.running || scanning || !monitoring)
            return;
        scanTimer.restart();
        scanner = adapter;
        scanner.discovering = true;
    }

    function stopScan() {
        scanTimer.stop();
        if (scanner)
            scanner.discovering = false;
        scanner = null;
    }

    Component.onDestruction: stopScan()
    onAdapterChanged: {
        stopScan();
        if (powerDeadline.running)
            endPowerRequest("Bluetooth adapter changed.");
        if (pending)
            finish("Bluetooth adapter changed.");
        if (adapter && powered && monitoring)
            scan();
    }
    onMonitoringChanged: if (!monitoring)
        stopScan()
    Timer {
        id: scanTimer
        interval: 8000
        onTriggered: root.stopScan()
    }

    property string pending: ""
    property string pendingAction: ""
    readonly property var target: devices.find(d => d.mac === pending) ?? null
    readonly property bool finished: {
        if (!pending)
            return false;
        switch (pendingAction) {
        case "pair":
            return !!target?.paired;
        case "connect":
            return !!target?.connected;
        case "disconnect":
            return !target?.connected;
        case "forget":
            return !target || (!target.paired && !target.connected);
        default:
            return false;
        }
    }

    function finish(message) {
        actionDeadline.stop();
        pending = "";
        pendingAction = "";
        error = message;
    }

    onFinishedChanged: if (finished)
        Qt.callLater(confirmAction)

    function confirmAction() {
        if (finished)
            finish("");
    }

    function toggleDevice(d) {
        act(d, d.connected ? "disconnect" : d.paired ? "connect" : "pair");
    }

    function forgetDevice(d) {
        act(d, "forget");
    }

    function act(d, action) {
        if (!powered || busy || pending || pairProc.running || !d?.node)
            return;
        error = "";
        pendingAction = action;
        actionDeadline.interval = action === "pair" ? 35000 : 20000;
        actionDeadline.restart();
        pending = d.mac;
        switch (action) {
        case "pair":
            // Keep the existing bluetoothctl / bt-agent pairing path.
            pairProc.command = [Config.bluetoothctl, "--timeout", "30", "pair", d.mac];
            pairProc.running = true;
            break;
        case "connect":
            d.node.trusted = true;
            d.node.connect();
            break;
        case "disconnect":
            d.node.disconnect();
            break;
        case "forget":
            d.node.forget();
            break;
        }
    }

    Process {
        id: pairProc
        onExited: code => {
            if (code !== 0 && root.pendingAction === "pair")
                root.finish("Pairing failed. Check pairing mode and bt-agent.");
        }
    }

    Timer {
        id: actionDeadline
        onTriggered: root.finish("Bluetooth action timed out: " + root.pendingAction)
    }
}
