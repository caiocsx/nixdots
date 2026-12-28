pragma Singleton

import Quickshell
import Quickshell.Bluetooth as BT
import QtQml

Singleton {
    id: root

    property bool menuOpen: false

    readonly property BT.BluetoothAdapter adapter: BT.Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BT.BluetoothAdapterState.Blocked
    readonly property bool changing: adapter?.state === BT.BluetoothAdapterState.Enabling || adapter?.state === BT.BluetoothAdapterState.Disabling
    readonly property bool scanning: adapter?.discovering ?? false
    readonly property list<BT.BluetoothDevice> devices: enabled ? adapter.devices.values : []
    readonly property list<BT.BluetoothDevice> paired: devices.filter(device => device.paired || device.connected).sort(compareDevices)
    readonly property list<BT.BluetoothDevice> nearby: devices.filter(device => !device.paired && !device.connected).sort(compareDevices)
    readonly property BT.BluetoothDevice current: paired.find(device => device.connected) ?? null
    readonly property bool connected: current !== null
    readonly property bool pairingActive: !!pairing.device || devices.some(device => device.pairing)
    readonly property bool busy: changing || operation.running
    readonly property BT.BluetoothDevice pending: operation.running ? operation.device : null
    readonly property string error: feedback.running && !feedback.device?.paired ? feedback.message : ""

    onMenuOpenChanged: {
        if (!menuOpen)
            feedback.stop();
    }

    onEnabledChanged: {
        if (!enabled)
            pairing.device = null;
    }

    onAdapterChanged: {
        pairing.device = null;
        feedback.stop();
        operation.stop();
    }

    function clearError(): void {
        feedback.stop();
    }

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

    function action(device: BT.BluetoothDevice): string {
        if (device.pairing)
            return "Cancel";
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
        if (!enabled || !device)
            return;

        if (device.pairing) {
            if (pairing.device === device)
                pairing.device = null;
            device.cancelPair();
            return;
        }

        if (busy || device.blocked)
            return;

        if (!device.connected && !device.paired) {
            if (pairingActive)
                return;
            clearError();
            pairing.watch(device, false);
            device.pair();
            return;
        }

        operation.startRequest(action(device), device);
        if (device.connected)
            device.disconnect();
        else
            device.connect();
    }

    function setTrusted(device: BT.BluetoothDevice, trusted: bool): void {
        if (device?.paired) {
            clearError();
            device.trusted = trusted;
        }
    }

    function forget(device: BT.BluetoothDevice): void {
        if (!enabled || busy || !device || !device.paired)
            return;

        operation.startRequest("Forget", device);
        device.forget();
    }

    Connections {
        id: pairing

        property BT.BluetoothDevice device
        property bool trustOnSuccess: false

        target: device

        function watch(targetDevice: BT.BluetoothDevice, trust: bool): void {
            device = targetDevice;
            trustOnSuccess = trust;
        }

        function onPairedChanged(): void {
            if (device?.paired && trustOnSuccess) {
                trustOnSuccess = false;
                root.setTrusted(device, true);
            }
        }

        function onPairingChanged(): void {
            if (!device || device.pairing)
                return;

            if (!device.paired)
                feedback.show("Pairing failed.", device);

            const path = device.dbusPath;
            device = null;
            BluetoothAgent.dismissPairing(path);
        }
    }

    Timer {
        // A rejected start may never emit pairingChanged.
        running: !!pairing.device && !pairing.device.pairing
        interval: 5000

        onTriggered: {
            const device = pairing.device;
            pairing.device = null;
            if (device && !device.paired)
                feedback.show("Pairing failed.", device);
        }
    }

    Connections {
        target: BluetoothAgent

        function onTrustRequested(target: BT.BluetoothDevice): void {
            if (target.paired) {
                root.setTrusted(target, true);
            } else if (target.pairing && (!pairing.device || pairing.device === target)) {
                pairing.watch(target, true);
            }
        }

        function onCanceled(path: string): void {
            if (pairing.device?.dbusPath === path)
                pairing.device = null;
        }

        function onInterrupted(path: string): void {
            if (pairing.device?.dbusPath !== path)
                return;
            feedback.show("Pairing interrupted.", pairing.device);
            pairing.device = null;
        }
    }

    Timer {
        id: feedback

        property BT.BluetoothDevice device
        property string message

        // Keep an unseen pairing failure briefly while the dialog has the menu closed.
        interval: device && !root.menuOpen ? 30000 : 4000

        function show(text: string, target: BT.BluetoothDevice): void {
            stop();
            message = text;
            device = target;
            start();
        }
    }

    Timer {
        id: operation

        property BT.BluetoothDevice device
        property string request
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
            case "Connect":
                return !!device?.connected;
            case "Disconnect":
                return !device?.connected;
            default:
                return false;
            }
        }

        interval: 15000

        onCompleteChanged: {
            if (complete)
                stop();
        }

        onTriggered: feedback.show(request + " timed out.", null)

        function startRequest(action: string, target: BT.BluetoothDevice): void {
            root.clearError();
            device = target;
            request = action;
            restart();
        }
    }
}
