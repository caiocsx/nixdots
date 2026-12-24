pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
    readonly property list<NetworkDevice> devices: Networking.devices.values

    readonly property bool wifiAvailable: Networking.wifiHardwareEnabled && devices.some(device => device.type === DeviceType.Wifi)
    readonly property bool wifiEnabled: Networking.wifiEnabled && Networking.wifiHardwareEnabled

    readonly property NetworkDevice ethernet: devices.find(device => device.type === DeviceType.Wired && device.connected) ?? null

    readonly property WifiDevice wifiDevice: devices.find(device => device.type === DeviceType.Wifi && device.connected) ?? null

    readonly property WifiNetwork wifi: wifiDevice?.networks.values.find(network => network.connected) ?? null

    readonly property bool ethernetConnected: ethernet !== null
    readonly property bool wifiConnected: wifi !== null
    readonly property bool connected: ethernetConnected || wifiConnected

    readonly property string ssid: wifi?.name ?? ""
    readonly property real strength: wifi?.signalStrength ?? 0

    function toggleWifi(): void {
        if (wifiAvailable)
            Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
