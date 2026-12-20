pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Bluetooth via bluetoothctl helpers: power, paired devices, connect/disconnect.
// Pairing requires a BlueZ agent (bt-agent user service) for confirmation prompts.
Singleton {
    id: root

    property bool available: false
    property bool powered: false
    property string device: ""        // name of the first connected device
    property var devices: []          // [{ mac, name, connected, paired, battery }]
    property string pending: ""       // MAC currently being acted on
    property string pendingAction: ""
    property bool busy: false
    property bool scanning: false
    property string error: ""

    property string lastAction: ""
    property string lastMac: ""
    property bool lastPoweredTarget: false
    property bool verifyAfterRefresh: false
    property bool postActionStatusPending: false
    property bool statusRefreshQueued: false
    property int verifyRetries: 0
    property bool scanAfterStatus: false

    // Keep a device being paired visible in "Nearby" until it actually connects,
    // so BlueZ's transient paired state doesn't make it jump/look connected.
    readonly property var pairedDevices: devices.filter(d => (d.paired || d.connected) && !(pending === d.mac && pendingAction === "pair" && !d.connected))
    readonly property var nearbyDevices: devices.filter(d => (!d.paired && !d.connected) || (pending === d.mac && pendingAction === "pair" && !d.connected))

    function refresh(withScan) {
        if (withScan)
            scanAfterStatus = true;
        if (statusProc.running) {
            statusRefreshQueued = true;
            return;
        }
        statusProc.running = true;
    }

    function requestPostActionRefresh() {
        postActionStatusPending = true;
        refresh();
    }

    function powerCommand(targetOn) {
        return [Config.bluetoothPowerScript, targetOn ? "on" : "off"];
    }

    function deviceCommand(action, mac) {
        return [Config.bluetoothDeviceScript, action, mac];
    }

    function toggle() {
        if (busy || !available)
            return;
        error = "";
        busy = true;
        lastAction = "power";
        lastMac = "";
        lastPoweredTarget = !powered;
        verifyAfterRefresh = true;
        postActionStatusPending = false;
        verifyRetries = 0;
        retryVerifyTimer.stop();
        toggleProc.command = powerCommand(lastPoweredTarget);
        toggleProc.running = true;
    }

    function toggleDevice(d) {
        if (devProc.running || !powered || !d || !/^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/.test(d.mac))
            return;
        error = "";
        pending = d.mac;
        lastMac = d.mac;
        lastAction = d.connected ? "disconnect" : (d.paired ? "connect" : "pair");
        pendingAction = lastAction;
        verifyAfterRefresh = true;
        postActionStatusPending = false;
        verifyRetries = 0;
        retryVerifyTimer.stop();
        devProc.command = deviceCommand(lastAction, d.mac);
        devProc.running = true;
    }

    function forgetDevice(d) {
        if (devProc.running || !d || !/^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/.test(d.mac))
            return;
        error = "";
        pending = d.mac;
        lastMac = d.mac;
        lastAction = "forget";
        pendingAction = "forget";
        verifyAfterRefresh = true;
        postActionStatusPending = false;
        verifyRetries = 0;
        retryVerifyTimer.stop();
        devProc.command = deviceCommand("forget", d.mac);
        devProc.running = true;
    }

    function scan() {
        if (!powered || scanning)
            return;
        error = "";
        scanning = true;
        scanProc.errorText = "";
        scanProc.command = ["sh", "-c", "timeout 8 bluetoothctl --timeout 8 scan on >/dev/null 2>&1 || true; bluetoothctl devices 2>/dev/null"];
        scanProc.running = true;
    }

    function clearPendingAction() {
        lastAction = "";
        lastMac = "";
        verifyRetries = 0;
    }

    function verifyAction() {
        if (!verifyAfterRefresh)
            return;
        verifyAfterRefresh = false;

        const action = lastAction;
        const mac = lastMac;

        if (action === "power") {
            if (powered !== lastPoweredTarget) {
                if (verifyRetries < 1) {
                    verifyRetries++;
                    verifyAfterRefresh = true;
                    retryVerifyTimer.restart();
                    return;
                }
                root.error = lastPoweredTarget ? "Could not turn Bluetooth on." : "Could not turn Bluetooth off.";
            } else if (lastPoweredTarget) {
                root.scanAfterStatus = true;
            }
            clearPendingAction();
            return;
        }

        const d = devices.find(x => x.mac === mac);
        if (action === "forget") {
            if (d && (d.paired || d.connected)) {
                if (verifyRetries < 1) {
                    verifyRetries++;
                    verifyAfterRefresh = true;
                    retryVerifyTimer.restart();
                    return;
                }
                root.error = "Could not remove the device.";
            }
            clearPendingAction();
            return;
        }
        if (action === "disconnect") {
            if (d && d.connected) {
                if (verifyRetries < 1) {
                    verifyRetries++;
                    verifyAfterRefresh = true;
                    retryVerifyTimer.restart();
                    return;
                }
                root.error = "Could not disconnect the device.";
            }
            clearPendingAction();
            return;
        }
        if (action === "connect" || action === "pair") {
            const ok = action === "pair" ? !!(d && (d.paired || d.connected)) : !!(d && d.connected);
            if (!ok) {
                if (verifyRetries < 1) {
                    verifyRetries++;
                    verifyAfterRefresh = true;
                    retryVerifyTimer.restart();
                    return;
                }
                root.error = action === "pair" ? "Pairing failed. Make sure the device is in pairing mode and bt-agent is running." : "Could not connect to the device.";
            }
            clearPendingAction();
        }
    }

    readonly property string statusScript: ['echo "$(timeout 3 bluetoothctl show 2>/dev/null | awk \'/Powered:/ {print $2; exit}\')"', 'timeout 3 bluetoothctl devices Connected 2>/dev/null | sed -n "s/^Device /C|/p"', '{ timeout 3 bluetoothctl devices Paired 2>/dev/null || timeout 3 bluetoothctl paired-devices 2>/dev/null; } | sed -n "s/^Device /P|/p"', 'for m in $(timeout 3 bluetoothctl devices Connected 2>/dev/null | awk \'{print $2}\'); do', '  b=$(timeout 2 bluetoothctl info "$m" 2>/dev/null | sed -n "s/.*Battery Percentage:.*(\\([0-9]*\\)).*/\\1/p" | head -n1)', '  [ -n "$b" ] && printf "B|%s|%s\\n" "$m" "$b"', 'done'].join("\n")

    Process {
        id: statusProc
        command: ["sh", "-c", root.statusScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                const state = (lines[0] ?? "").trim();
                root.available = state === "yes" || state === "no";
                root.powered = state === "yes";

                const map = {};
                const connected = {};
                const batteries = {};
                for (const l of lines) {
                    if (l.startsWith("B|")) {
                        const parts = l.split("|");
                        if (parts.length >= 3)
                            batteries[parts[1]] = parts[2];
                        continue;
                    }
                    if (!l.startsWith("C|") && !l.startsWith("P|"))
                        continue;
                    const rest = l.slice(2);
                    const mac = rest.split(" ")[0];
                    const name = rest.slice(mac.length + 1) || mac;
                    if (l.startsWith("C|"))
                        connected[mac] = true;
                    const prev = map[mac] ?? {};
                    map[mac] = {
                        mac: mac,
                        name: name,
                        connected: false,
                        paired: l.startsWith("P|") || !!prev.paired,
                        battery: prev.battery ?? ""
                    };
                }
                for (const d of root.devices)
                    if (!d.paired && !d.connected && !map[d.mac])
                        map[d.mac] = d;
                for (const mac in connected)
                    if (map[mac])
                        map[mac].connected = true;
                for (const mac in batteries)
                    if (map[mac])
                        map[mac].battery = batteries[mac];

                root.devices = Object.values(map).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name));
                const first = root.devices.find(d => d.connected);
                root.device = root.powered && first ? first.name : "";

                const queued = root.statusRefreshQueued;
                root.statusRefreshQueued = false;

                if (root.verifyAfterRefresh && root.postActionStatusPending && !queued) {
                    root.postActionStatusPending = false;
                    root.verifyAction();
                } else if (!root.postActionStatusPending) {
                    // No action awaiting verification; keep any unrelated refresh behavior.
                }

                if (root.scanAfterStatus) {
                    root.scanAfterStatus = false;
                    if (root.powered && !root.scanning)
                        root.scan();
                }

                if (queued)
                    statusProc.running = true;
            }
        }
    }

    Process {
        id: toggleProc
        onExited: (code, status) => {
            root.busy = false;
            root.requestPostActionRefresh();
        }
    }

    Process {
        id: devProc
        onExited: (code, status) => {
            root.pending = "";
            root.pendingAction = "";
            root.requestPostActionRefresh();
        }
    }

    Process {
        id: scanProc
        property string errorText: ""
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const d of root.devices)
                    found[d.mac] = d;
                const lines = text.split("\n");
                for (const line of lines) {
                    const match = line.match(/^Device\s+(([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2})\s+(.+)$/);
                    if (!match)
                        continue;
                    const previous = found[match[1]];
                    found[match[1]] = {
                        mac: match[1],
                        name: match[3],
                        connected: previous?.connected ?? false,
                        paired: previous?.paired ?? false,
                        battery: previous?.battery ?? ""
                    };
                }
                root.devices = Object.values(found).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name));
            }
        }
        stderr: StdioCollector {
            onStreamFinished: scanProc.errorText = text.trim()
        }
        onExited: (code, status) => {
            root.scanning = false;
            if (root.devices.length === 0 && scanProc.errorText)
                root.error = scanProc.errorText.split("\n").filter(Boolean).pop();
            root.refresh();
        }
    }

    Timer {
        id: retryVerifyTimer
        interval: 500
        repeat: false
        onTriggered: root.requestPostActionRefresh()
    }

    Component.onCompleted: refresh()
}
