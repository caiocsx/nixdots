import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography

Rectangle {
    id: field
    required property var network
    required property bool selected
    required property bool connecting
    required property string errorMessage
    property bool revealed: false
    property alias text: passInput.text

    function focusInput(): void {
        passInput.forceActiveFocus();
    }
    Layout.fillWidth: true
    implicitHeight: 30
    radius: Theme.radiusSmall
    color: Theme.bg
    border.color: field.errorMessage !== "" ? Theme.danger : (passInput.activeFocus ? Theme.subtext : Theme.border)
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: (field.connecting || field.errorMessage !== "") ? 8 : 4
        spacing: Theme.compactSpacing
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            TextInput {
                id: passInput
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                visible: !field.connecting && field.errorMessage === ""
                color: Theme.text
                selectionColor: Theme.selectionBg
                selectedTextColor: Theme.selectionFg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 1
                font.letterSpacing: field.revealed ? 0 : 4
                echoMode: field.revealed ? TextInput.Normal : TextInput.Password
                selectByMouse: true
                clip: true
                enabled: !field.connecting
                onTextChanged: {
                    if (text.length > 0)
                        Network.clearConnectError(field.network.name);
                }
                onVisibleChanged: if (visible && field.selected && !field.connecting)
                    Qt.callLater(() => passInput.forceActiveFocus())
                onAccepted: {
                    if (!field.connecting && text.length > 0)
                        Network.connect(field.network, text);
                }
            }
            StyledText {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                visible: !field.connecting && field.errorMessage === "" && passInput.text === ""
                text: "Password"
                color: Theme.muted
                font.pixelSize: Theme.fontSize - 1
                elide: Text.ElideRight
            }
            StyledText {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                visible: field.connecting || field.errorMessage !== ""
                text: field.connecting ? "Connecting..." : field.errorMessage
                color: field.errorMessage !== "" ? Theme.danger : Theme.muted
                font.pixelSize: Theme.fontSize - 1
                elide: Text.ElideRight
            }
        }
        IconText {
            visible: !field.connecting && field.errorMessage === ""
            text: field.revealed ? Icons.eyeOff : Icons.eye
            color: eyeMouse.containsMouse ? Theme.text : Theme.muted
            font.pixelSize: 14
            MouseArea {
                id: eyeMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: field.revealed = !field.revealed
            }
        }
    }
}
