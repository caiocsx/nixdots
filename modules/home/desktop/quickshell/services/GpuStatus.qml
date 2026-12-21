pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// GPU activity from PCI runtime power state, NVIDIA SMI, or DRM busy counters.
Singleton {
    id: root

    property bool available: false
    property string name: ""
    property int utilization: 0
    property string runtimeStatus: "unknown"
    readonly property bool running: available && (utilization > 0 || runtimeStatus === "active")
    readonly property string summary: !available ? "GPU activity unavailable" : name + " · " + (running ? "running" : "idle") + (runtimeStatus !== "unknown" ? " · runtime " + runtimeStatus : "") + " · " + utilization + "%"

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }

    Process {
        id: proc
        command: [Config.gpuStatusScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split("|");
                root.available = fields.length >= 3 && fields[0] !== "";
                root.name = root.available ? fields[0] : "";
                root.utilization = root.available ? Math.max(0, Math.min(100, parseInt(fields[1]) || 0)) : 0;
                root.runtimeStatus = root.available ? fields[2] : "unknown";
            }
        }
    }
}
