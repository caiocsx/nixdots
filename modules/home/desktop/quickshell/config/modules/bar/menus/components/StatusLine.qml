import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components

RowLayout {
    id: root

    required property string status
    property string error: ""

    Layout.fillWidth: true
    spacing: Theme.spacing.md

    Rectangle {
        visible: root.error !== ""
        implicitWidth: 3
        implicitHeight: Theme.font.sm
        color: Theme.red
    }

    StyledText {
        Layout.fillWidth: true
        text: root.error || root.status
        textFormat: Text.PlainText
        color: root.error ? Theme.foreground : Theme.muted
        font.pixelSize: Theme.font.sm
        elide: Text.ElideRight
    }
}
