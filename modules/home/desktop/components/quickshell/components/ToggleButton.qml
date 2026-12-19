// Prominent full-height toggle button with icon, label, status badge, and switch.

import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string statusText: ""
    property bool checked: false
    property bool dangerWhenOff: false

    signal clicked

    readonly property bool alertOff: !checked && dangerWhenOff
    readonly property color stateAccent: checked ? Theme.accent : alertOff ? Theme.danger : Theme.border

    Layout.fillWidth: true
    implicitWidth: contentRow.implicitWidth + 24
    implicitHeight: 40
    radius: Theme.radiusSmall
    opacity: enabled ? 1 : 0.45
    color: checked ? Theme.withAlpha(Theme.accent, mouse.containsMouse ? 0.26 : 0.16) : alertOff ? Theme.withAlpha(Theme.danger, mouse.containsMouse ? 0.24 : 0.14) : (mouse.containsMouse ? Theme.surface2 : Theme.surface)
    border.width: 1
    border.color: stateAccent
    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }
    Behavior on border.color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.checked ? Theme.accent : root.alertOff ? Theme.danger : Theme.muted
            font.family: Theme.iconFont
            font.pixelSize: 18
        }

        Text {
            Layout.fillWidth: true
            text: root.label
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 1
            font.bold: true
            elide: Text.ElideRight
        }

        Text {
            visible: root.statusText !== ""
            text: root.statusText
            color: root.checked ? Theme.accent : root.alertOff ? Theme.danger : Theme.muted
            font.family: Theme.font
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        Rectangle {
            id: track
            implicitWidth: 36
            implicitHeight: 20
            radius: Theme.radiusSmall > 0 ? 10 : 0
            color: root.checked ? Theme.accent : root.alertOff ? Theme.withAlpha(Theme.danger, 0.3) : Theme.surface2
            border.width: 1
            border.color: root.checked ? Theme.accent : root.alertOff ? Theme.danger : Theme.border
            Behavior on color {
                ColorAnimation {
                    duration: Theme.animFast
                }
            }

            Rectangle {
                width: 12
                height: 12
                radius: Theme.radiusSmall > 0 ? 6 : 0
                anchors.verticalCenter: parent.verticalCenter
                x: root.checked ? parent.width - width - 4 : 4
                color: root.checked ? Theme.accentFg : root.alertOff ? Theme.danger : Theme.text
                Behavior on x {
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
