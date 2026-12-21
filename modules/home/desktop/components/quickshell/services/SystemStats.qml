pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Live telemetry from /proc and /sys.
Singleton {
    id: root

    property real cpu: 0          // 0..1
    property int temp: 0          // °C, 0 = unreadable
    property real memUsed: 0      // KiB
    property real memTotal: 0     // KiB
    readonly property real mem: memTotal > 0 ? memUsed / memTotal : 0

    property real diskUsed: 0
    property real diskTotal: 0
    readonly property real disk: diskTotal > 0 ? diskUsed / diskTotal : 0

    property var prevCpu: null
    property bool cpuReady: false

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }

    function formatKiB(k) {
        return (k / 1048576).toFixed(1) + "G";
    }

    function parse(text) {
        const l = text.trim().split("\n");
        if (l.length < 3)
            return;

        const c = l[0].trim().split(/\s+/).map(Number);
        const idle = c[3] + c[4];
        const total = c.reduce((a, b) => a + b, 0);
        const now = Date.now();
        cpuReady = !!prevCpu && now - prevCpu.time < 6000 && total > prevCpu.total;
        if (cpuReady)
            cpu = 1 - (idle - prevCpu.idle) / (total - prevCpu.total);
        prevCpu = {
            time: now,
            idle: idle,
            total: total
        };

        const m = l[1].trim().split(/\s+/).map(Number);
        memTotal = m[0];
        memUsed = m[0] - m[1];

        temp = Math.round(Number(l[2]) / 1000);

        const diskFields = (l[3] ?? "").trim().split(/\s+/);
        diskUsed = Number(diskFields[0]) || 0;
        diskTotal = Number(diskFields[1]) || 0;
    }

    Process {
        id: proc
        command: [Config.systemStatsScript]

        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }
}
