// Bar item: icon + optional label. Left/right/middle click and scroll.

import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property color iconColor: Theme.text
    property color labelColor: Theme.subtext
    property bool dimmed: false
    property bool tabular: false

    signal clicked
    signal rightClicked
    signal middleClicked
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth + 16
    implicitHeight: Theme.barHeight - 8
    radius: Theme.radiusSmall
    color: "transparent"
    opacity: dimmed ? 0.55 : 1

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.iconColor
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize - 3
        }
        Text {
            visible: root.label !== ""
            Layout.maximumWidth: 220
            text: root.label
            color: root.labelColor
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.features: root.tabular ? ({
                    tnum: 1
                }) : ({})
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton)
                root.rightClicked();
            else if (event.button === Qt.MiddleButton)
                root.middleClicked();
            else
                root.clicked();
        }
        onWheel: event => root.scrolled(event.angleDelta.y)
    }
}
