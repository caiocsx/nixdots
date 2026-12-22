import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography

Rectangle {
    id: netCard
    required property var modelData
    required property bool selected
    signal select(string ssid)
    readonly property bool needsPassword: Network.secure(modelData) && !modelData.connected
    readonly property bool connectingThis: Network.connecting === modelData.name
    readonly property string connectError: Network.connectErrorSsid === modelData.name ? Network.connectError : ""
    onConnectErrorChanged: {
        if (connectError !== "") {
            password.text = "";
            password.revealed = false;
            wrongPasswordTimer.restart();
        } else {
            wrongPasswordTimer.stop();
            password.text = "";
        }
    }
    Timer {
        id: wrongPasswordTimer
        interval: 3000
        repeat: false
        onTriggered: {
            if (netCard.connectError !== "") {
                Network.clearConnectError(netCard.modelData.name);
                password.text = "";
                if (netCard.selected)
                    Qt.callLater(() => password.focusInput());
            }
        }
    }
    Layout.fillWidth: true
    implicitHeight: netCol.implicitHeight + 14
    radius: Theme.radiusSmall
    color: selected ? Theme.withAlpha(Theme.accent, 0.10) : (netMouse.containsMouse ? Theme.cardSurface : "transparent")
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
        anchors.margins: Theme.cardPadding
        spacing: Theme.cardSpacing
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.cardSpacing
            IconText {
                text: Icons.wifiStrength[Math.min(4, Math.floor(netCard.modelData.signalStrength * 5))]
                color: netCard.connectError !== "" ? Theme.danger : Theme.subtext
                font.pixelSize: 16
            }
            StyledText {
                Layout.fillWidth: true
                text: netCard.modelData.name
                font.pixelSize: Theme.fontSize - 1
                elide: Text.ElideRight
            }
            IconText {
                visible: Network.secure(netCard.modelData)
                text: Icons.lock
                color: Theme.muted
                font.pixelSize: 13
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: netCard.selected
            spacing: Theme.rowSpacing

            PasswordInput {
                id: password
                visible: netCard.needsPassword
                network: netCard.modelData
                selected: netCard.selected
                connecting: netCard.connectingThis
                errorMessage: netCard.connectError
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
                enabled: Network.connecting === "" && !Network.busy && (!netCard.needsPassword || password.text.length > 0)
                onClicked: {
                    Network.connect(netCard.modelData, password.text);
                }
            }
            TextButton {
                visible: !netCard.connectingThis && netCard.connectError === ""
                text: Icons.close
                onClicked: {
                    Network.clearConnectError(netCard.modelData.name);
                    select("");
                    password.text = "";
                    password.revealed = false;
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
                select("");
                password.revealed = false;
            } else {
                select(netCard.modelData.name);
                password.revealed = false;
            }
        }
    }
}
