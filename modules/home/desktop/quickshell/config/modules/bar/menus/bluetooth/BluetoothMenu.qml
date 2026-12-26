pragma ComponentBehavior: Bound

import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core
import qs.services as Services
import qs.components

ColumnLayout {
    id: root

    readonly property Services.Bluetooth bluetooth: Services.Bluetooth
    readonly property bool powered: bluetooth.enabled && !bluetooth.changing

    spacing: Theme.spacing.xl

    onPoweredChanged: {
        if (!powered)
            bluetooth.stopScan();
    }

    Component.onDestruction: root.bluetooth.stopScan()

    Timer {
        interval: 0
        running: root.powered

        onTriggered: root.bluetooth.scan()
    }

    TextMetrics {
        id: connectionLabel

        font.family: Theme.font.family
        font.pixelSize: Theme.font.sm
        text: "Disconnect"
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing.xl

        Icon {
            Layout.preferredWidth: 36
            text: Icons.bluetoothIcon(root.bluetooth.available, root.bluetooth.enabled, root.bluetooth.connected)
            color: root.powered ? Theme.accent : Theme.muted
            font.pixelSize: Theme.font.xxxl
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.xs

            StyledText {
                Layout.fillWidth: true
                text: !root.bluetooth.available ? "Bluetooth unavailable" : root.bluetooth.current?.name || (root.powered ? "Bluetooth on" : "Bluetooth off")
                textFormat: Text.PlainText
                font.bold: true
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: {
                    if (!root.bluetooth.available)
                        return "No adapter detected";
                    if (root.bluetooth.blocked)
                        return "Bluetooth blocked";
                    if (root.bluetooth.changing)
                        return "Changing power…";
                    if (!root.powered)
                        return "Turn Bluetooth on to find devices";
                    if (root.bluetooth.connected)
                        return "Connected";
                    const count = root.bluetooth.paired.length;
                    return count + (count === 1 ? " paired device" : " paired devices");
                }
                color: Theme.muted
                font.pixelSize: Theme.font.sm
                elide: Text.ElideRight
            }
        }

        Toggle {
            visible: root.bluetooth.available
            checked: root.bluetooth.enabled
            busy: root.bluetooth.busy || root.bluetooth.blocked
            Accessible.name: "Bluetooth"

            onToggled: root.bluetooth.toggle()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        visible: root.powered
        implicitHeight: 1
        color: Theme.border
    }

    StyledText {
        Layout.fillWidth: true
        visible: text !== ""
        text: root.bluetooth.error
        color: Theme.red
        font.pixelSize: Theme.font.sm
        wrapMode: Text.Wrap
    }

    DeviceSection {
        visible: root.powered && devices.length > 0
        paired: true
        devices: root.bluetooth.paired
    }

    DeviceSection {
        visible: root.powered
        paired: false
        devices: root.bluetooth.nearby
    }

    component DeviceSection: ColumnLayout {
        id: section

        required property bool paired
        required property list<BluetoothDevice> devices

        Layout.fillWidth: true
        spacing: Theme.spacing.md

        RowLayout {
            Layout.fillWidth: true

            StyledText {
                Layout.fillWidth: true
                text: section.paired ? "PAIRED DEVICES" : "NEARBY DEVICES"
                font.pixelSize: Theme.font.sm
                font.bold: true
                font.letterSpacing: 1
            }

            ActionButton {
                visible: !section.paired
                enabled: !root.bluetooth.scanning && !root.bluetooth.busy
                glyph: Icons.refresh
                Accessible.name: root.bluetooth.scanning ? "Scanning…" : "Scan for devices"

                onClicked: root.bluetooth.scan()
            }
        }

        StyledText {
            visible: !section.paired && !list.count
            text: root.bluetooth.scanning ? "Looking for devices…" : "No devices found"
            color: Theme.muted
            font.pixelSize: Theme.font.sm
        }

        ListView {
            id: list

            readonly property int maxHeight: 184

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, maxHeight)
            visible: count > 0
            activeFocusOnTab: false
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: section.devices

            delegate: FocusScope {
                id: row

                required property BluetoothDevice modelData
                required property int index

                readonly property string deviceName: modelData.name || modelData.address
                readonly property bool canToggle: !root.bluetooth.busy && !modelData.pairing && !modelData.blocked
                readonly property bool pending: modelData.pairing || root.bluetooth.pending === modelData
                readonly property bool tabTarget: ListView.isCurrentItem

                width: list.width
                height: Math.max(34, actions.implicitHeight + 2 * Theme.spacing.md)

                onActiveFocusChanged: {
                    if (activeFocus)
                        list.currentIndex = index;
                }

                T.Button {
                    id: pairButton

                    anchors.fill: parent
                    visible: !section.paired
                    focus: !section.paired
                    activeFocusOnTab: activeFocus || row.tabTarget
                    enabled: row.canToggle
                    hoverEnabled: true
                    Accessible.name: "Pair " + row.deviceName

                    background: Rectangle {
                        color: pairButton.hovered || pairButton.activeFocus ? Theme.highlight : "transparent"
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    onClicked: root.bluetooth.toggleDevice(row.modelData)
                }

                RowLayout {
                    id: actions

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.spacing.lg
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacing.lg

                    Icon {
                        text: row.modelData.connected ? Icons.bluetoothConnected : Icons.bluetooth
                        color: row.modelData.connected ? Theme.accent : Theme.muted
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacing.xs

                        StyledText {
                            Layout.fillWidth: true
                            text: row.deviceName
                            textFormat: Text.PlainText
                            font.pixelSize: Theme.font.sm
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            visible: section.paired || row.pending
                            text: root.bluetooth.status(row.modelData)
                            color: row.modelData.connected || row.pending ? Theme.accent : Theme.muted
                            font.pixelSize: Theme.font.xs
                            elide: Text.ElideRight
                        }
                    }

                    ActionButton {
                        Layout.minimumWidth: Math.ceil(connectionLabel.advanceWidth) + 2 * horizontalPadding
                        visible: section.paired
                        focus: section.paired
                        activeFocusOnTab: activeFocus || row.tabTarget
                        enabled: row.canToggle
                        text: root.bluetooth.action(row.modelData)
                        Accessible.name: text + " " + row.deviceName

                        onClicked: root.bluetooth.toggleDevice(row.modelData)
                    }

                    ActionButton {
                        visible: row.modelData.paired
                        activeFocusOnTab: activeFocus || row.tabTarget
                        enabled: !root.bluetooth.busy
                        glyph: Icons.trash
                        Accessible.name: "Forget " + row.deviceName

                        onClicked: root.bluetooth.forget(row.modelData)
                    }
                }
            }
        }
    }
}
