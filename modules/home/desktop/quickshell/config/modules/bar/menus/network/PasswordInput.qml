import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components

Rectangle {
    id: root

    property alias text: input.text
    property bool revealed: false

    signal accepted

    implicitHeight: reveal.implicitHeight + 2 * Theme.spacing.xs
    color: Theme.background
    border.color: input.activeFocus ? Theme.accent : Theme.border

    onVisibleChanged: {
        if (!visible) {
            input.clear();
            revealed = false;
        }
    }

    function focusInput(): void {
        input.forceActiveFocus();
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.lg
        anchors.rightMargin: Theme.spacing.xs
        spacing: Theme.spacing.sm

        TextInput {
            id: input

            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.font.family
            font.pixelSize: Theme.font.sm
            color: Theme.foreground
            selectionColor: Theme.selected
            selectedTextColor: Theme.foreground
            echoMode: root.revealed ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            selectByMouse: true
            clip: true
            Accessible.name: "Wi-Fi password"

            onAccepted: root.accepted()

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: !input.length
                text: "Password"
                font.pixelSize: Theme.font.sm
                color: Theme.muted
            }
        }

        ActionButton {
            id: reveal

            glyph: root.revealed ? Icons.eyeOff : Icons.eye
            Accessible.name: root.revealed ? "Hide password" : "Show password"

            onClicked: root.revealed = !root.revealed
        }
    }
}
