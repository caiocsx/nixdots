pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQml

Singleton {
    id: root

    property WifiNetwork pending
    readonly property string error: feedback.running ? feedback.message : ""
    readonly property WifiNetwork passwordErrorNetwork: feedback.running ? feedback.network : null
    readonly property list<NetworkDevice> devices: Networking.devices.values
    readonly property WiredDevice ethernet: devices.find(device => device.type === DeviceType.Wired && device.connected) ?? null
    readonly property WifiDevice wifiDevice: devices.find(device => device.type === DeviceType.Wifi && device.connected) ?? devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property bool wifiAvailable: Networking.wifiHardwareEnabled && !!wifiDevice
    readonly property bool wifiEnabled: wifiAvailable && Networking.wifiEnabled
    readonly property list<WifiNetwork> networks: wifiEnabled ? wifiDevice.networks.values.filter(network => network.name) : []
    readonly property list<WifiNetwork> known: networks.filter(network => network.known || network.connected)
    readonly property list<WifiNetwork> otherNetworks: networks.filter(network => !network.known && !network.connected)
    readonly property WifiNetwork wifi: known.find(network => network.connected) ?? null
    readonly property bool ethernetConnected: ethernet !== null
    readonly property bool wifiConnected: wifi !== null
    readonly property bool connected: ethernetConnected || wifiConnected
    readonly property string ssid: wifi?.name ?? ""
    readonly property real strength: wifi?.signalStrength ?? 0
    readonly property bool busy: timeout.running
    readonly property string progress: {
        switch (timeout.action) {
        case "forget":
            return "Removing…";
        case "disconnect":
            return "Disconnecting…";
        default:
            return "Connecting…";
        }
    }

    signal passwordRequired(WifiNetwork network)

    onPendingChanged: {
        if (!pending && busy)
            finish(timeout.action === "forget" ? "" : "Network unavailable.", null);
    }

    onWifiEnabledChanged: {
        if (!wifiEnabled)
            finish("", null);
    }

    function toggleWifi(): void {
        if (wifiAvailable && !busy) {
            clearError();
            Networking.wifiEnabled = !Networking.wifiEnabled;
        }
    }

    function secure(network: WifiNetwork): bool {
        return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
    }

    function supportsPassword(network: WifiNetwork): bool {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }

    function clearError(): void {
        feedback.stop();
    }

    function finish(message: string, passwordNetwork: WifiNetwork): void {
        timeout.stop();
        pending = null;
        if (message)
            feedback.show(message, passwordNetwork);
        else
            feedback.stop();
    }

    function toggleConnection(network: WifiNetwork): void {
        request(network, network.connected ? "disconnect" : "connect", "");
    }

    function forget(network: WifiNetwork): void {
        request(network, "forget", "");
    }

    function join(network: WifiNetwork, password: string): void {
        request(network, "connect", password);
    }

    function request(network: WifiNetwork, action: string, password: string): void {
        if (busy || !wifiEnabled || !network || network.stateChanging)
            return;

        clearError();
        pending = network;
        timeout.action = action;
        timeout.restart();
        if (action === "forget")
            network.forget();
        else if (action === "disconnect")
            network.disconnect();
        else if (password)
            network.connectWithPsk(password);
        else
            network.connect();
    }

    Connections {
        target: root.pending

        function onConnectedChanged(): void {
            if (timeout.action !== "forget" && root.pending.connected === (timeout.action === "connect"))
                root.finish("", null);
        }

        function onKnownChanged(): void {
            if (timeout.action === "forget" && !root.pending.known)
                root.finish("", null);
        }

        function onConnectionFailed(reason): void {
            const network = root.pending;
            if (reason === ConnectionFailReason.NoSecrets && root.supportsPassword(network)) {
                root.finish("Check the Wi-Fi password.", network);
                root.passwordRequired(network);
            } else {
                root.finish("Connection failed.", null);
            }
        }
    }

    Timer {
        id: feedback

        property string message
        property WifiNetwork network

        interval: 4000

        function show(text: string, target: WifiNetwork): void {
            stop();
            message = text;
            network = target;
            start();
        }
    }

    Timer {
        id: timeout

        property string action

        interval: 30000

        onTriggered: root.finish("Request timed out.", null)
    }
}
