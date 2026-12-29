import QtQuick
import QtQuick.Layouts
import qs.core

Rectangle {
    id: root

    required property string accessibleName

    property string placeholder: "Password"
    property bool allowReveal: false
    property bool responseVisible: false
    property alias text: input.text

    signal accepted

    implicitHeight: reveal.implicitHeight + 2 * Theme.spacing.xs
    color: Theme.background
    border.color: input.activeFocus ? Theme.accent : Theme.border

    onVisibleChanged: {
        if (!visible)
            clear();
    }

    function clear(): void {
        input.clear();
        reveal.checked = false;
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
            activeFocusOnTab: true
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.font.family
            font.pixelSize: Theme.font.sm
            font.letterSpacing: echoMode === TextInput.Password ? 4 : 0
            color: Theme.foreground
            selectionColor: Theme.selected
            selectedTextColor: Theme.foreground
            echoMode: root.responseVisible || reveal.checked ? TextInput.Normal : TextInput.Password
            passwordMaskDelay: 0
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            selectByMouse: true
            clip: true
            Accessible.name: root.accessibleName

            onAccepted: root.accepted()

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: !input.length
                text: root.placeholder
                font.pixelSize: Theme.font.sm
                color: Theme.muted
            }
        }

        ActionButton {
            id: reveal

            visible: root.allowReveal && !root.responseVisible
            checkable: true
            glyph: checked ? Icons.eyeOff : Icons.eye
            Accessible.name: checked ? "Hide password" : "Show password"
        }
    }
}
