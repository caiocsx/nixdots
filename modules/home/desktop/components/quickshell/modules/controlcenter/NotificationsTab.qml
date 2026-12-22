import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components.controls
import qs.components.containers
import qs.components.typography

ColumnLayout {
    id: root
    property real pageHeight: 0
    property int notifTick: 0
    Timer {
        interval: 30000
        repeat: true
        running: root.visible
        onTriggered: root.notifTick++
    }

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.gap

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing

        SectionHeader {
            Layout.fillWidth: true
            text: "NOTIFICATIONS"
        }

        Text {
            text: "DND"
            color: Notifications.dnd ? Theme.accent : Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
        }
        MiniToggle {
            checked: Notifications.dnd
            onToggled: Notifications.toggleDnd()
        }

        TextButton {
            text: Icons.trash + "  Clear all"
            enabled: Notifications.count > 0
            onClicked: Notifications.clearAll()
        }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: Math.max(emptyState.implicitHeight, root.pageHeight - Theme.controlHeight - root.spacing)
        visible: Notifications.count === 0

        ColumnLayout {
            id: emptyState
            anchors.centerIn: parent
            spacing: Theme.rowSpacing
            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: Theme.gap
                text: Notifications.dnd ? Icons.bellSleep : Icons.bellOutline
                color: Theme.muted
                font.family: Theme.iconFont
                font.pixelSize: 34
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "No notifications"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.bold: true
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Notifications.dnd ? "Do not disturb is on." : "You're all caught up."
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 12
            }
        }
    }

    Repeater {
        model: Notifications.groups

        ColumnLayout {
            id: group
            required property var modelData
            Layout.fillWidth: true
            spacing: Theme.cardSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.cardSpacing

                Text {
                    Layout.fillWidth: true
                    text: group.modelData.app
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 1
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    visible: group.modelData.items.length > 1
                    text: String(group.modelData.items.length)
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 10
                }

                TextButton {
                    text: "Clear"
                    onClicked: group.modelData.items.slice().forEach(n => Notifications.dismiss(n))
                }
            }

            Repeater {
                model: group.modelData.items

                NotifCard {
                    required property var modelData
                    Layout.fillWidth: true
                    compact: true
                    notif: modelData
                    refreshTick: root.notifTick
                }
            }
        }
    }
}
