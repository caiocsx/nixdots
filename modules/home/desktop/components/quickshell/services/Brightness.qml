pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Screen brightness via brightnessctl (backlight class).
Singleton {
    id: root
    property int revision: 0

    property bool available: false
    property real value: 0       // 0..1
    property real pending: -1

    readonly property int minPercent: 1

    function refresh() {
        if (!Config.brightnessAvailable) {
            available = false;
            return;
        }
        if (!statusProc.running && !setProc.running) {
            statusProc.requestRevision = revision;
            statusProc.running = true;
        }
    }

    function setValue(v) {
        if (!available)
            return;
        v = Math.max(0, Math.min(1, v));
        value = v;
        pending = v;
        if (!setProc.running)
            flush();
    }

    function flush() {
        if (pending < 0)
            return;
        const pct = Math.max(minPercent, Math.round(pending * 100));
        setProc.command = ["brightnessctl", "-q", "-c", "backlight", "set", pct + "%"];
        pending = -1;
        revision++;
        setProc.running = true;
    }

    Process {
        id: statusProc
        property int requestRevision: 0
        command: ["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -m -c backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (statusProc.requestRevision !== root.revision) {
                    return;
                }
                const f = text.trim().split(",");
                const cur = parseInt(f[2]);
                const max = parseInt(f[4]);
                root.available = Config.brightnessAvailable && f.length >= 5 && max > 0;
                if (root.available)
                    root.value = cur / max;
            }
        }
    }

    Process {
        id: setProc
        onExited: root.flush()
    }

    Component.onCompleted: refresh()
}
