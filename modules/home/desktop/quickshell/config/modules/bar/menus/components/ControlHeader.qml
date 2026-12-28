import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components

RowLayout {
    id: root

    required property string icon
    required property color iconColor
    required property string title
    required property string status
    required property string accessibleName

    property alias error: statusLine.error
    property alias toggleVisible: toggle.visible
    property alias checked: toggle.checked
    property alias busy: toggle.busy

    signal toggled

    Layout.fillWidth: true
    spacing: Theme.spacing.xl
    opacity: enabled ? 1 : 0.5

    Icon {
        Layout.preferredWidth: 36
        text: root.icon
        color: root.iconColor
        font.pixelSize: Theme.font.xxxl
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing.xs

        StyledText {
            Layout.fillWidth: true
            text: root.title
            textFormat: Text.PlainText
            font.bold: true
            elide: Text.ElideRight
        }

        StatusLine {
            id: statusLine

            status: root.status
        }
    }

    Toggle {
        id: toggle

        Accessible.name: root.accessibleName

        onToggled: root.toggled()
    }
}
