pragma Singleton

import Quickshell
import Quickshell.Bluetooth as BT
import QtQml

Singleton {
    id: root

    readonly property BT.BluetoothAdapter adapter: BT.Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BT.BluetoothAdapterState.Blocked
    readonly property bool changing: adapter?.state === BT.BluetoothAdapterState.Enabling || adapter?.state === BT.BluetoothAdapterState.Disabling
    readonly property bool scanning: discovery.running || (adapter?.discovering ?? false)
    readonly property list<BT.BluetoothDevice> devices: enabled ? adapter.devices.values : []
    readonly property list<BT.BluetoothDevice> paired: devices.filter(device => device.paired || device.connected).sort(compareDevices)
    readonly property list<BT.BluetoothDevice> nearby: devices.filter(device => !device.paired && !device.connected).sort(compareDevices)
    readonly property BT.BluetoothDevice current: paired.find(device => device.connected) ?? null
    readonly property bool connected: current !== null
    readonly property bool busy: changing || operation.running
    readonly property BT.BluetoothDevice pending: operation.running ? operation.device : null
    readonly property string error: operation.error

    onAdapterChanged: {
        stopScan();
        operation.stop();
        operation.error = "";
    }

    Component.onDestruction: stopScan()

    function compareDevices(a: BT.BluetoothDevice, b: BT.BluetoothDevice): int {
        if (a.connected !== b.connected)
            return a.connected ? -1 : 1;

        const left = (a.name || a.address).toLowerCase();
        const right = (b.name || b.address).toLowerCase();
        return left.localeCompare(right) || a.address.localeCompare(b.address);
    }

    function toggle(): void {
        if (!available || blocked || busy)
            return;

        operation.startRequest(enabled ? "Disable" : "Enable", null);
        adapter.enabled = !enabled;
    }

    function scan(): void {
        if (!enabled || blocked || scanning || busy || discovery.running)
            return;

        operation.error = "";
        discovery.owner = adapter;
        discovery.restart();
        adapter.discovering = true;
    }

    function stopScan(): void {
        discovery.stop();
        if (discovery.owner)
            discovery.owner.discovering = false;
        discovery.owner = null;
    }

    function action(device: BT.BluetoothDevice): string {
        return device.connected ? "Disconnect" : device.paired ? "Connect" : "Pair";
    }

    function status(device: BT.BluetoothDevice): string {
        if (pending === device)
            return operation.progress;
        if (device.pairing)
            return "Pairing…";
        if (device.state === BT.BluetoothDeviceState.Connecting)
            return "Connecting…";
        if (device.state === BT.BluetoothDeviceState.Disconnecting)
            return "Disconnecting…";
        if (device.connected)
            return device.batteryAvailable ? "Connected · " + Math.round(device.battery * 100) + "%" : "Connected";
        return device.blocked ? "Blocked" : device.paired ? "Paired" : device.address;
    }

    function toggleDevice(device: BT.BluetoothDevice): void {
        if (!enabled || busy || !device || device.pairing || device.blocked)
            return;

        operation.startRequest(action(device), device);
        if (device.connected)
            device.disconnect();
        else if (device.paired)
            device.connect();
        else
            device.pair();
    }

    function forget(device: BT.BluetoothDevice): void {
        if (!enabled || busy || !device || !device.paired)
            return;

        operation.startRequest("Forget", device);
        device.forget();
    }

    Timer {
        id: discovery

        property BT.BluetoothAdapter owner

        interval: 15000

        onTriggered: {
            if (owner && !owner.discovering)
                operation.error = "Could not scan for devices.";
            root.stopScan();
        }
    }

    Timer {
        id: operation

        property BT.BluetoothDevice device
        property string request
        property string error
        readonly property string progress: {
            switch (request) {
            case "Enable":
                return "Enabling…";
            case "Disable":
                return "Disabling…";
            case "Forget":
                return "Removing…";
            default:
                return request + "ing…";
            }
        }
        readonly property bool complete: {
            switch (request) {
            case "Enable":
                return root.enabled && !root.changing;
            case "Disable":
                return !root.enabled && !root.changing;
            case "Forget":
                return !device?.paired;
            case "Pair":
                return !!device?.paired;
            case "Connect":
                return !!device?.connected;
            case "Disconnect":
                return !device?.connected;
            default:
                return false;
            }
        }

        interval: request === "Pair" ? 60000 : 15000

        onCompleteChanged: {
            if (complete)
                stop();
        }
        onTriggered: error = request + " timed out. Try again."

        function startRequest(action: string, target: BT.BluetoothDevice): void {
            error = "";
            device = target;
            request = action;
            restart();
        }
    }
}
