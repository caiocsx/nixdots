pragma Singleton

import Quickshell
import Quickshell.Bluetooth as BT

Singleton {
    readonly property BT.BluetoothAdapter adapter: BT.Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool connected: enabled && adapter.devices.values.some(device => device.connected)

    function toggle(): void {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }
}
