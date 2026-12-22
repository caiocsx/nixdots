// Compact toggle switch used in popup headers.
import QtQuick
import qs.config

Rectangle {
    id: root

    property bool checked: false
    property bool busy: false
    signal toggled

    implicitWidth: 40
    implicitHeight: 22
    radius: 0
    color: checked ? Theme.accent : Theme.surface2
    border.width: 1
    border.color: checked ? Theme.accent : Theme.border
    opacity: busy ? 0.6 : 1

    Rectangle {
        width: 16
        height: 16
        x: root.checked ? parent.width - width - 3 : 3
        y: 3
        radius: 0
        color: root.checked ? Theme.accentFg : Theme.muted
        Behavior on x {
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: !root.busy
        onClicked: root.toggled()
    }
}
