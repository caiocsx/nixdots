import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core

ColumnLayout {
    id: root

    property string label: ""
    property string suffix: ""
    property bool showHeader: label.length > 0
    property color fillColor: Theme.accent
    property alias from: slider.from
    property alias to: slider.to
    property alias stepSize: slider.stepSize
    property alias value: slider.value
    readonly property alias pressed: slider.pressed

    signal moved(real value)
    signal committed(real value)

    Layout.fillWidth: true
    spacing: Theme.spacing.md
    opacity: enabled ? 1 : 0.5

    RowLayout {
        Layout.fillWidth: true
        visible: root.showHeader
        spacing: Theme.spacing.md

        StyledText {
            Layout.fillWidth: true
            text: root.label.toUpperCase()
            color: Theme.muted
            font.pixelSize: Theme.font.sm
            font.letterSpacing: 1
            elide: Text.ElideRight
        }

        StyledText {
            text: root.value + root.suffix
            font.pixelSize: Theme.font.sm
        }
    }

    T.Slider {
        id: slider

        Layout.fillWidth: true
        implicitHeight: 20
        to: 100
        stepSize: 1
        snapMode: T.Slider.SnapAlways
        Accessible.name: root.label

        background: Rectangle {
            y: (slider.height - height) / 2
            width: slider.width
            height: 4
            color: Theme.surface

            Rectangle {
                width: parent.width * slider.position
                x: slider.mirrored ? parent.width - width : 0
                height: parent.height
                color: root.fillColor
            }
        }

        handle: Rectangle {
            implicitWidth: 12
            implicitHeight: implicitWidth
            x: slider.visualPosition * (slider.width - width)
            y: (slider.height - height) / 2
            color: slider.visualFocus ? Theme.accent : Theme.foreground
            scale: slider.pressed ? 1.2 : 1

            Behavior on scale {
                NumberAnimation {
                    duration: Theme.animation.fast
                    easing.type: Theme.animation.easing
                }
            }
        }

        onMoved: root.moved(value)

        onPressedChanged: {
            if (!pressed)
                root.committed(value);
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }
}
