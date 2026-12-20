import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
    id: root
    property string selectedSsid: ""
    property bool showPassword: false
    spacing: 10

    function refresh() {
        Network.refresh(true);
        Network.refreshDetails();
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: Network.ethConnected ? Icons.ethernet : (Network.enabled ? Icons.wifiStrength[Math.min(4, Math.floor(Network.wifiSignal / 20))] : Icons.wifiOff)
            color: Network.online ? Theme.accent : Theme.muted
            font.family: Theme.iconFont
            font.pixelSize: 24
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: Network.ethConnected ? "Ethernet" + (Network.ethSpeed ? " (" + Network.ethSpeed + ")" : "") : (Network.ssid !== "" ? Network.ssid : "Not connected")
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: Network.ethConnected ? "Connected" : !Network.enabled ? "Wi-Fi is off" : Network.ssid !== "" ? "Connected" : "Disconnected"
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        MiniToggle {
            visible: Network.hasWifi
            checked: Network.enabled
            busy: Network.busy
            onToggled: Network.toggle()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        visible: Network.online
        implicitHeight: detailsGrid.implicitHeight + 4
        color: "transparent"

        GridLayout {
            id: detailsGrid
            anchors.left: parent.left
            anchors.right: parent.right
            columns: 2
            columnSpacing: 16
            rowSpacing: 6

            Repeater {
                model: [
                    {
                        k: "Receiving",
                        v: Network.formatRate(Network.rxRateBps)
                    },
                    {
                        k: "Sending",
                        v: Network.formatRate(Network.txRateBps)
                    },
                    {
                        k: "Downloaded",
                        v: Network.formatBytes(Network.totalRxBytes)
                    },
                    {
                        k: "Uploaded",
                        v: Network.formatBytes(Network.totalTxBytes)
                    }
                ]
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 6
                    Text {
                        text: modelData.k
                        color: Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 11
                        Layout.preferredWidth: 78
                    }
                    Text {
                        Layout.fillWidth: true
                        text: modelData.v
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 1
        color: Theme.border
        visible: Network.hasWifi
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: errText.implicitHeight + 14
        visible: Network.error !== ""
        color: Theme.surface
        border.color: Theme.danger
        radius: Theme.radiusSmall
        Text {
            id: errText
            anchors.fill: parent
            anchors.margins: 8
            text: Network.error
            color: Theme.danger
            font.family: Theme.font
            font.pixelSize: 12
            wrapMode: Text.Wrap
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Network.hasWifi && Network.enabled && Network.knownNetworks.length > 0
        Text {
            Layout.fillWidth: true
            text: "KNOWN NETWORKS"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
        Text {
            visible: Network.scanning
            text: "Scanning…"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
        }
    }

    Repeater {
        model: Network.knownNetworks
        delegate: Rectangle {
            id: knownCard
            required property var modelData
            readonly property bool selected: root.selectedSsid === modelData.ssid
            Layout.fillWidth: true
            implicitHeight: knownCol.implicitHeight + 14
            radius: Theme.radiusSmall
            color: modelData.active ? Theme.surface : (selected || knownMouse.containsMouse ? Theme.surface : "transparent")
            border.width: modelData.active ? 1 : 0
            border.color: modelData.active ? Theme.border : "transparent"
            MouseArea {
                id: knownMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }

            ColumnLayout {
                id: knownCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 8
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: Icons.wifiStrength[Math.min(4, Math.floor(knownCard.modelData.signal / 20))]
                        color: knownCard.modelData.active ? Theme.accent : Theme.subtext
                        font.family: Theme.iconFont
                        font.pixelSize: 16
                    }
                    Text {
                        Layout.fillWidth: true
                        text: knownCard.modelData.ssid
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                    }
                    Text {
                        visible: knownCard.modelData.secure
                        text: Icons.lock
                        color: Theme.muted
                        font.family: Theme.iconFont
                        font.pixelSize: 13
                    }
                    Text {
                        visible: knownCard.modelData.active
                        text: "CONNECTED"
                        color: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: 9
                        font.letterSpacing: 0.5
                    }
                    TextButton {
                        visible: !knownCard.modelData.active
                        text: Network.connecting === knownCard.modelData.ssid ? "…" : "Connect"
                        enabled: Network.connecting === "" && !Network.busy
                        onClicked: Network.connect(knownCard.modelData, "")
                    }
                    TextButton {
                        visible: knownCard.modelData.active
                        text: "Disconnect"
                        enabled: Network.connecting === "" && !Network.busy
                        onClicked: Network.disconnect()
                    }
                    TextButton {
                        text: Icons.trash
                        enabled: !Network.busy && Network.connecting === ""
                        onClicked: Network.forget(knownCard.modelData)
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                z: -1
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedSsid = knownCard.selected ? "" : knownCard.modelData.ssid
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Network.hasWifi && Network.enabled
        Text {
            Layout.fillWidth: true
            text: "OTHER NETWORKS"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
        TextButton {
            text: Network.scanning ? "Scanning…" : Icons.refresh + " Scan"
            enabled: Network.enabled && !Network.scanning && !Network.busy
            onClicked: Network.scan(true)
        }
    }

    Rectangle {
        Layout.fillWidth: true
        visible: Network.hasWifi && (!Network.enabled || (Network.otherNetworks.length === 0 && Network.knownNetworks.length === 0))
        implicitHeight: emptyNet.implicitHeight + 24
        color: "transparent"
        border.color: Theme.border
        radius: Theme.radiusSmall
        Text {
            id: emptyNet
            anchors.fill: parent
            anchors.margins: 10
            text: !Network.enabled ? "Turn Wi-Fi on to find nearby networks." : Network.scanning ? "Scanning for nearby networks…" : "No networks found."
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
    }

    Repeater {
        model: Network.otherNetworks
        delegate: Rectangle {
            id: netCard
            required property var modelData
            readonly property bool selected: root.selectedSsid === modelData.ssid
            readonly property bool needsPassword: modelData.secure && !modelData.known && !modelData.active
            readonly property bool connectingThis: Network.connecting === modelData.ssid
            readonly property string connectError: Network.connectErrorSsid === modelData.ssid ? Network.connectError : ""
            onConnectErrorChanged: {
                if (connectError !== "") {
                    passInput.text = "";
                    root.showPassword = false;
                    wrongPasswordTimer.restart();
                } else {
                    wrongPasswordTimer.stop();
                    passInput.text = "";
                }
            }
            Timer {
                id: wrongPasswordTimer
                interval: 3000
                repeat: false
                onTriggered: {
                    if (netCard.connectError !== "") {
                        Network.clearConnectError(netCard.modelData.ssid);
                        passInput.text = "";
                        if (netCard.selected)
                            Qt.callLater(() => passInput.forceActiveFocus());
                    }
                }
            }
            Layout.fillWidth: true
            implicitHeight: netCol.implicitHeight + 14
            radius: Theme.radiusSmall
            color: selected || netMouse.containsMouse ? Theme.surface : "transparent"
            MouseArea {
                id: netMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }

            ColumnLayout {
                id: netCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 8
                spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: Icons.wifiStrength[Math.min(4, Math.floor(netCard.modelData.signal / 20))]
                        color: netCard.connectError !== "" ? Theme.danger : Theme.subtext
                        font.family: Theme.iconFont
                        font.pixelSize: 16
                    }
                    Text {
                        Layout.fillWidth: true
                        text: netCard.modelData.ssid
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                    }
                    Text {
                        visible: netCard.modelData.secure
                        text: Icons.lock
                        color: Theme.muted
                        font.family: Theme.iconFont
                        font.pixelSize: 13
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: netCard.selected
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        visible: netCard.needsPassword
                        implicitHeight: 30
                        radius: Theme.radiusSmall
                        color: Theme.bg
                        border.color: netCard.connectError !== "" ? Theme.danger : (passInput.activeFocus ? Theme.subtext : Theme.border)
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: (netCard.connectingThis || netCard.connectError !== "") ? 8 : 4
                            spacing: 4
                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                TextInput {
                                    id: passInput
                                    anchors.fill: parent
                                    verticalAlignment: TextInput.AlignVCenter
                                    visible: !netCard.connectingThis && netCard.connectError === ""
                                    color: Theme.text
                                    selectionColor: Theme.selectionBg
                                    selectedTextColor: Theme.selectionFg
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    font.letterSpacing: root.showPassword ? 0 : 4
                                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                                    selectByMouse: true
                                    clip: true
                                    enabled: !netCard.connectingThis
                                    onTextChanged: {
                                        if (text.length > 0)
                                            Network.clearConnectError(netCard.modelData.ssid);
                                    }
                                    onVisibleChanged: if (visible && netCard.selected && !netCard.connectingThis)
                                        Qt.callLater(() => passInput.forceActiveFocus())
                                    onAccepted: {
                                        if (!netCard.connectingThis && text.length > 0)
                                            Network.connect(netCard.modelData, text);
                                    }
                                }
                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: TextInput.AlignVCenter
                                    visible: !netCard.connectingThis && netCard.connectError === "" && passInput.text === ""
                                    text: "Password"
                                    color: Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    elide: Text.ElideRight
                                }
                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: TextInput.AlignVCenter
                                    visible: netCard.connectingThis || netCard.connectError !== ""
                                    text: netCard.connectingThis ? "Connecting..." : netCard.connectError
                                    color: netCard.connectError !== "" ? Theme.danger : Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    elide: Text.ElideRight
                                }
                            }
                            Text {
                                visible: !netCard.connectingThis && netCard.connectError === ""
                                text: root.showPassword ? Icons.eyeOff : Icons.eye
                                color: eyeMouse.containsMouse ? Theme.text : Theme.muted
                                font.family: Theme.iconFont
                                font.pixelSize: 14
                                MouseArea {
                                    id: eyeMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.showPassword = !root.showPassword
                                }
                            }
                        }
                    }

                    TextButton {
                        visible: !netCard.needsPassword
                        Layout.fillWidth: true
                        text: netCard.connectingThis ? "Connecting..." : "Open network"
                        enabled: false
                    }
                    TextButton {
                        visible: !netCard.connectingThis && netCard.connectError === ""
                        text: Icons.check
                        primary: true
                        enabled: Network.connecting === "" && !Network.busy && (!netCard.needsPassword || passInput.text.length > 0)
                        onClicked: {
                            Network.connect(netCard.modelData, passInput.text);
                        }
                    }
                    TextButton {
                        visible: !netCard.connectingThis && netCard.connectError === ""
                        text: Icons.close
                        onClicked: {
                            Network.clearConnectError(netCard.modelData.ssid);
                            root.selectedSsid = "";
                            passInput.text = "";
                            root.showPassword = false;
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                z: -1
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (netCard.selected) {
                        if (netCard.connectingThis || netCard.connectError !== "")
                            return;
                        root.selectedSsid = "";
                        root.showPassword = false;
                    } else {
                        root.selectedSsid = netCard.modelData.ssid;
                        root.showPassword = false;
                    }
                }
            }
        }
    }
}
