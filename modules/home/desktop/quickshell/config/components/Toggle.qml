import QtQuick
import QtQuick.Templates as T
import qs.core

T.Switch {
    id: root

    property bool busy: false
    readonly property int inset: Theme.spacing.sm

    implicitWidth: 34
    implicitHeight: 20
    enabled: !busy
    opacity: busy ? 0.5 : 1

    indicator: Rectangle {
        anchors.fill: parent
        color: root.checked ? Theme.accent : Theme.surface
        border.color: root.visualFocus ? Theme.foreground : root.checked ? Theme.accent : Theme.border

        Rectangle {
            width: parent.height - 2 * root.inset
            height: width
            anchors.verticalCenter: parent.verticalCenter
            x: root.inset + root.visualPosition * (parent.width - width - 2 * root.inset)
            color: root.checked ? Theme.background : Theme.muted

            Behavior on x {
                enabled: !root.pressed

                NumberAnimation {
                    duration: Theme.animation.normal
                    easing.type: Theme.animation.easing
                }
            }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
