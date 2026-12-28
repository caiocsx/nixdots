pragma Singleton

import Quickshell
import Quickshell.Bluetooth as BT
import Quickshell.Io
import QtQml

Singleton {
    id: root

    property bool ready: false
    property var request: null
    readonly property bool enabled: Quickshell.env("QS_DISABLE_BLUETOOTH_AGENT") !== "1"
    readonly property string kind: request?.kind ?? ""
    readonly property BT.BluetoothDevice device: request ? BT.Bluetooth.devices.values.find(item => item.dbusPath === request.device) ?? null : null
    readonly property string address: device?.address ?? (request ? request.device.split("/dev_").pop().replace(/_/g, ":") : "")
    readonly property bool displayOnly: kind === "DisplayPasskey" || kind === "DisplayPinCode"

    readonly property bool canTrust: !!device && !device.trusted && !displayOnly && (device.paired || device.pairing)
    readonly property string serviceName: {
        const uuid = request?.service ?? "";
        const match = /^0000([0-9a-f]{4})-0000-1000-8000-00805f9b34fb$/i.exec(uuid);
        if (!match)
            return uuid;

        const profiles = {
            "1101": "Serial port (SPP)",
            "1105": "Object transfer (OPP)",
            "1106": "File transfer (FTP)",
            "1108": "Headset (HSP)",
            "110a": "Audio source (A2DP)",
            "110b": "Audio sink (A2DP)",
            "110c": "Media remote target (AVRCP)",
            "110d": "Audio streaming (A2DP)",
            "110e": "Media remote control (AVRCP)",
            "110f": "Media remote controller (AVRCP)",
            "1112": "Headset audio gateway (HSP)",
            "1115": "Personal area network (PAN)",
            "1116": "Network access point (NAP)",
            "111e": "Hands-free calling (HFP)",
            "111f": "Hands-free audio gateway (HFP)",
            "1124": "Input device (HID)",
            "112e": "Phone book client (PBAP)",
            "112f": "Phone book server (PBAP)",
            "1130": "Phone book access (PBAP)",
            "1132": "Message access server (MAP)",
            "1133": "Message notifications (MAP)",
            "1134": "Message access (MAP)"
        };
        return profiles[match[1].toLowerCase()] ?? uuid;
    }

    signal canceled(string path)
    signal interrupted(string path)
    signal trustRequested(BT.BluetoothDevice target)

    function confirm(value: string, trust: bool): void {
        if (!ready || !request || displayOnly)
            return;
        if (trust && canTrust)
            trustRequested(device);
        respond(true, value);
    }

    function respond(accept: bool, value: string): void {
        if (!request || !ready)
            return;

        const path = request.device;
        agent.write(JSON.stringify({
            id: request.id,
            accept,
            value
        }) + "\n");
        if (!accept) {
            if (displayOnly && device?.pairing)
                device.cancelPair();
            canceled(path);
        }
        request = null;
    }

    function dismissPairing(path: string): void {
        if (request?.device === path && kind !== "AuthorizeService")
            respond(false, "");
    }

    function receive(line: string): void {
        const event = JSON.parse(line);
        switch (event.event) {
        case "ready":
            ready = true;
            break;
        case "prompt":
            request = event;
            break;
        case "close":
            if (request && !displayOnly)
                interrupted(request.device);
            request = null;
            break;
        }
    }

    Process {
        id: agent

        command: [Quickshell.shellPath("bluetooth-agent")]
        stdinEnabled: true
        running: root.enabled

        stdout: SplitParser {
            onRead: data => root.receive(data)
        }

        onExited: {
            if (root.request)
                root.interrupted(root.request.device);
            root.ready = false;
            root.request = null;
            if (root.enabled)
                retry.restart();
        }
    }

    Timer {
        id: retry

        interval: 5000

        onTriggered: agent.running = true
    }
}
