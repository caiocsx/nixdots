import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "system"

ColumnLayout {
    id: root
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.sectionSpacing

    Timer {
        interval: 3000
        running: root.visible
        triggeredOnStart: true
        repeat: true
        onTriggered: {
            SystemStats.refresh();
            GpuStatus.refresh();
        }
    }

    // CPU utilization needs two samples. Avoid a three-second wait on first open.
    Timer {
        interval: 450
        running: root.visible
        onTriggered: SystemStats.refresh()
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: Theme.cardSpacing
        rowSpacing: Theme.cardSpacing

        UsageCard {
            icon: Icons.cpu
            title: "CPU"
            available: SystemStats.cpuReady
            ratio: SystemStats.cpu
            subtitle: SystemStats.temp > 0 ? SystemStats.temp + " °C" : "Temperature unavailable"
        }
        UsageCard {
            icon: Icons.memory
            title: "RAM"
            available: SystemStats.memTotal > 0
            ratio: SystemStats.mem
            subtitle: available ? SystemStats.formatKiB(SystemStats.memUsed) + " / " + SystemStats.formatKiB(SystemStats.memTotal) : "Memory unavailable"
        }
        UsageCard {
            icon: Icons.gpu
            title: "GPU"
            available: GpuStatus.available
            ratio: GpuStatus.utilization / 100
            subtitle: available ? GpuStatus.name.replace(/^(?:NVIDIA\s+)?GeForce\s+|^NVIDIA\s+/i, "").replace(/\s+Laptop GPU$/i, "") : "GPU unavailable"
        }
        UsageCard {
            icon: Icons.disk
            title: "DISK /"
            available: SystemStats.diskTotal > 0
            ratio: SystemStats.disk
            subtitle: available ? SystemStats.formatKiB(SystemStats.diskUsed) + " / " + SystemStats.formatKiB(SystemStats.diskTotal) : "Disk unavailable"
        }
    }

    PowerProfileSelector {}
}
