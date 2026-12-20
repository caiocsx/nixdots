import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
    spacing: 10

    function refresh() {
        Bluetooth.refresh(true);
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: !Bluetooth.available ? Icons.bluetoothOff : (Bluetooth.powered ? (Bluetooth.device ? Icons.bluetoothOn : Icons.bluetooth) : Icons.bluetoothOff)
            color: Bluetooth.powered ? Theme.accent : Theme.muted
            font.family: Theme.iconFont
            font.pixelSize: 24
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: !Bluetooth.available ? "Bluetooth unavailable" : (Bluetooth.device || (Bluetooth.powered ? "Bluetooth on" : "Bluetooth off"))
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: !Bluetooth.available ? "No adapter detected" : !Bluetooth.powered ? "Turn Bluetooth on to find devices" : Bluetooth.device ? "Connected" : (Bluetooth.pairedDevices.length + " paired device" + (Bluetooth.pairedDevices.length === 1 ? "" : "s"))
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        MiniToggle {
            visible: Bluetooth.available
            checked: Bluetooth.powered
            busy: Bluetooth.busy
            onToggled: Bluetooth.toggle()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 1
        color: Theme.border
    }

    Text {
        Layout.fillWidth: true
        visible: Bluetooth.error !== ""
        text: Bluetooth.error
        color: Theme.danger
        font.family: Theme.font
        font.pixelSize: 11
        wrapMode: Text.Wrap
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Bluetooth.powered && Bluetooth.pairedDevices.length > 0
        Text {
            Layout.fillWidth: true
            text: "PAIRED DEVICES"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
    }

    Repeater {
        model: Bluetooth.pairedDevices
        delegate: Rectangle {
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: pairedCol.implicitHeight + 14
            radius: Theme.radiusSmall
            color: modelData.connected ? Theme.surface : (pMouse.containsMouse ? Theme.surface : "transparent")
            border.width: modelData.connected ? 1 : 0
            border.color: modelData.connected ? Theme.border : "transparent"
            MouseArea {
                id: pMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }

            ColumnLayout {
                id: pairedCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 8
                spacing: 2
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: modelData.connected ? Icons.bluetoothOn : Icons.bluetooth
                        color: modelData.connected ? Theme.accent : Theme.subtext
                        font.family: Theme.iconFont
                        font.pixelSize: 16
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize - 1
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: {
                                if (Bluetooth.pending === modelData.mac) {
                                    if (Bluetooth.pendingAction === "pair") return "Pairing…";
                                    if (Bluetooth.pendingAction === "connect") return "Connecting…";
                                    if (Bluetooth.pendingAction === "disconnect") return "Disconnecting…";
                                    if (Bluetooth.pendingAction === "forget") return "Removing…";
                                    return "Working…";
                                }
                                return modelData.connected ? (modelData.battery ? "Connected · " + modelData.battery + "%" : "Connected") : "Paired";
                            }
                            color: (Bluetooth.pending === modelData.mac || modelData.connected) ? Theme.accent : Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                    TextButton {
                        text: (modelData.connected ? "Disconnect" : "Connect")
                        enabled: Bluetooth.pending === "" && Bluetooth.powered
                        primary: !modelData.connected
                        onClicked: Bluetooth.toggleDevice(modelData)
                    }
                    TextButton {
                        text: Icons.trash
                        enabled: Bluetooth.pending === "" && Bluetooth.powered
                        onClicked: Bluetooth.forgetDevice(modelData)
                    }
                }
            }
        }
    }


    RowLayout {
        Layout.fillWidth: true
        visible: Bluetooth.powered
        Text {
            Layout.fillWidth: true
            text: "NEARBY DEVICES"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
        TextButton {
            text: Icons.refresh
            enabled: Bluetooth.powered && !Bluetooth.scanning && !Bluetooth.busy
            onClicked: Bluetooth.scan()
        }
    }

    Text {
        Layout.fillWidth: true
        visible: !Bluetooth.powered || (Bluetooth.powered && Bluetooth.nearbyDevices.length === 0)
        text: !Bluetooth.available ? "Bluetooth adapter unavailable." : !Bluetooth.powered ? "Turn Bluetooth on to find nearby devices." : Bluetooth.scanning ? "Scanning for nearby devices…" : "No nearby devices found."
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        Layout.topMargin: 4
        Layout.bottomMargin: 4
    }

    Repeater {
        model: Bluetooth.nearbyDevices
        delegate: Rectangle {
            required property var modelData
            Layout.fillWidth: true
            visible: Bluetooth.powered
            implicitHeight: (Bluetooth.pending === modelData.mac && Bluetooth.pendingAction === "pair") ? 42 : 34
            radius: Theme.radiusSmall
            color: nMouse.containsMouse ? Theme.surface : "transparent"

            MouseArea {
                id: nMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                enabled: Bluetooth.pending === "" && Bluetooth.powered
                onClicked: Bluetooth.toggleDevice(modelData)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8
                Text {
                    text: Icons.bluetooth
                    color: Theme.subtext
                    font.family: Theme.iconFont
                    font.pixelSize: 16
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: modelData.name
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                    }
                    Text {
                        visible: Bluetooth.pending === modelData.mac && Bluetooth.pendingAction === "pair"
                        Layout.fillWidth: true
                        text: "Pairing…"
                        color: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
