import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core
import qs.services as Services
import qs.components

FocusScope {
    id: root

    required property BluetoothDevice device
    required property bool paired
    required property int connectionWidth
    required property bool expanded

    readonly property Services.Bluetooth bluetooth: Services.Bluetooth
    readonly property string deviceName: device.name || device.address
    readonly property bool canToggle: !bluetooth.busy && !device.blocked
    readonly property bool pending: device.pairing || bluetooth.pending === device
    readonly property bool currentRow: ListView.isCurrentItem

    signal expansionRequested

    implicitHeight: Math.max(34, content.implicitHeight + 2 * Theme.spacing.md)

    Rectangle {
        anchors.fill: parent
        color: root.expanded ? Theme.selected : deviceButton.hovered || deviceButton.activeFocus ? Theme.highlight : "transparent"
        border.color: deviceButton.activeFocus ? Theme.accent : "transparent"
    }

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.lg
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.sm
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.md

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.lg

            T.Button {
                id: deviceButton

                Layout.fillWidth: true
                implicitHeight: contentItem.implicitHeight
                enabled: root.paired ? root.device.paired : root.canToggle && !root.bluetooth.pairingActive
                focus: enabled
                activeFocusOnTab: activeFocus || root.currentRow
                hoverEnabled: true
                Accessible.name: {
                    if (!root.paired)
                        return "Pair " + root.deviceName;
                    return (root.expanded ? "Hide settings for " : "Show settings for ") + root.deviceName;
                }

                onClicked: {
                    if (root.paired)
                        root.expansionRequested();
                    else
                        root.bluetooth.toggleDevice(root.device);
                }

                contentItem: RowLayout {
                    spacing: Theme.spacing.lg

                    Icon {
                        text: root.device.connected ? Icons.bluetoothConnected : Icons.bluetooth
                        color: root.device.connected ? Theme.accent : Theme.muted
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacing.xs

                        StyledText {
                            Layout.fillWidth: true
                            text: root.deviceName
                            textFormat: Text.PlainText
                            font.pixelSize: Theme.font.sm
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            visible: root.paired || root.pending
                            text: root.bluetooth.status(root.device)
                            color: root.device.connected || root.pending ? Theme.accent : Theme.muted
                            font.pixelSize: Theme.font.xs
                            elide: Text.ElideRight
                        }
                    }
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
            }

            ActionButton {
                Layout.minimumWidth: root.connectionWidth + 2 * horizontalPadding
                visible: root.paired || root.device.pairing
                focus: visible && !deviceButton.enabled
                activeFocusOnTab: activeFocus || root.currentRow
                enabled: root.device.pairing || root.canToggle
                text: root.bluetooth.action(root.device)
                Accessible.name: text + " " + root.deviceName

                onClicked: root.bluetooth.toggleDevice(root.device)
            }

            ActionButton {
                visible: root.device.paired
                activeFocusOnTab: activeFocus || root.currentRow
                enabled: !root.bluetooth.busy && !root.device.pairing
                glyph: Icons.trash
                Accessible.name: "Forget " + root.deviceName

                onClicked: root.bluetooth.forget(root.device)
            }
        }

        RowLayout {
            visible: root.expanded
            spacing: Theme.spacing.lg

            Toggle {
                activeFocusOnTab: activeFocus || root.currentRow
                checked: root.device.trusted
                busy: root.pending
                Accessible.name: "Trust " + root.deviceName + " for all services"

                onToggled: root.bluetooth.setTrusted(root.device, checked)
            }

            StyledText {
                text: "Trust this device"
                font.pixelSize: Theme.font.sm
                color: root.device.trusted ? Theme.accent : Theme.muted
            }
        }
    }
}
