import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root
    property string icon: ""
    property string label: ""
    property bool checked: false
    property bool busy: false
    signal toggled

    Layout.fillWidth: true
    Layout.preferredHeight: Theme.quickToggleHeight
    radius: Theme.radiusSmall
    color: checked ? Theme.withAlpha(Theme.accent, mouse.containsMouse ? 0.20 : 0.12) : (mouse.containsMouse ? Theme.surface2 : Theme.cardSurface)
    border.width: checked ? 1 : 0
    border.color: Theme.accent
    opacity: enabled ? 1 : 0.55
    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.cardPadding
        spacing: 5
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.icon
            color: root.checked ? Theme.accent : Theme.muted
            font.family: Theme.iconFont
            font.pixelSize: 18
        }
        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.label
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 10
            font.bold: root.checked
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled && !root.busy
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.toggled()
    }
}
