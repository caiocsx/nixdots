import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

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

    component UsageCard: ControlCard {
        id: card
        required property string icon
        required property string title
        required property string subtitle
        required property real ratio
        property bool available: true
        readonly property color tint: ratio >= 0.9 ? Theme.rose : ratio >= 0.8 ? Theme.yellow : Theme.accent

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 190
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.popupPadding
            spacing: Theme.gap
            RowLayout {
                spacing: Theme.cardSpacing
                Text {
                    text: card.icon
                    font.family: Theme.iconFont
                    font.pixelSize: Theme.iconSize
                    color: Theme.accent
                }
                SectionHeader {
                    text: card.title
                    font.pixelSize: 12
                    color: Theme.subtext
                }
            }
            Text {
                Layout.fillHeight: true
                verticalAlignment: Text.AlignVCenter
                text: card.available ? Math.round(card.ratio * 100) + "%" : "—"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 32
                font.bold: true
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                color: Theme.border
                Rectangle {
                    width: card.available ? parent.width * Math.max(0, Math.min(1, card.ratio)) : 0
                    height: parent.height
                    color: card.tint
                }
            }
            Text {
                Layout.fillWidth: true
                text: card.subtitle
                font.family: Theme.font
                font.pixelSize: 12
                color: Theme.subtext
                elide: Text.ElideRight
            }
        }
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

    SectionHeader {
        text: "POWER PROFILE"
    }

    RowLayout {
        visible: PowerProfile.available
        Layout.fillWidth: true
        spacing: Theme.compactSpacing
        Repeater {
            model: PowerProfile.profiles
            QuickToggle {
                required property string modelData
                Layout.preferredWidth: 1
                icon: modelData === "performance" ? Icons.speed : modelData === "power-saver" ? Icons.leaf : Icons.balance
                label: PowerProfile.pretty(modelData)
                checked: modelData === PowerProfile.current
                busy: PowerProfile.applying
                onToggled: PowerProfile.set(modelData)
            }
        }
    }

    Text {
        Layout.fillWidth: true
        visible: !PowerProfile.available || PowerProfile.error !== ""
        text: PowerProfile.error || "Power profile service unavailable"
        color: PowerProfile.error ? Theme.danger : Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
        wrapMode: Text.Wrap
    }
}
