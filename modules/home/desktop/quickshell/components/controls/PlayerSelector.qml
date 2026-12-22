import QtQuick
import Quickshell.Services.Mpris
import QtQuick.Layouts
import QtQuick.Controls as Controls
import qs.config

Item {
    id: root

    property var players: []
    property MprisPlayer activePlayer: null
    readonly property bool expanded: menu.visible
    signal playerSelected(MprisPlayer player)

    implicitWidth: 158
    implicitHeight: Theme.controlHeight
    visible: players.length > 1
    onVisibleChanged: if (!visible)
        menu.close()

    function toggle() {
        if (expanded)
            menu.close();
        else if (players.length > 1)
            menu.open();
    }

    Rectangle {
        anchors.fill: parent
        color: trigger.containsMouse || root.expanded ? Theme.surface2 : Theme.cardSurface
        border.width: 1
        border.color: trigger.containsMouse || root.expanded ? Theme.accent : Theme.border
        radius: Theme.radiusSmall

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.cardPadding
            spacing: Theme.rowSpacing
            Text {
                text: String.fromCodePoint(0xF075A)
                color: Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: Theme.iconSize - 2
            }
            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.activePlayer?.identity || root.activePlayer?.dbusName || "No players"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 2
                elide: Text.ElideRight
            }
            Rectangle {
                implicitWidth: 1
                implicitHeight: Theme.controlHeight - 2
                color: Theme.border
            }
            Item {
                Layout.preferredWidth: Theme.controlHeight - Theme.rowSpacing
                Layout.fillHeight: true
                // A geometric chevron stays centered regardless of font metrics.
                Item {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: -Theme.rowSpacing / 2
                    width: 12
                    height: 8
                    rotation: root.expanded ? 180 : 0
                    Repeater {
                        model: 2
                        Rectangle {
                            required property int index
                            x: index * 5
                            y: 3
                            width: 7
                            height: 2
                            rotation: index === 0 ? -45 : 45
                            color: root.expanded ? Theme.accent : Theme.text
                            antialiasing: true
                        }
                    }
                }
            }
        }
        MouseArea {
            id: trigger
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggle()
        }
    }

    Controls.Popup {
        id: menu
        parent: root
        width: root.width
        height: 2 * padding + Math.min(2, list.count) * Theme.controlHeight
        y: -height - Theme.compactSpacing
        padding: Theme.compactSpacing
        focus: true
        closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutsideParent
        onOpened: list.positionViewAtIndex(Math.max(0, root.players.findIndex(p => p.dbusName === root.activePlayer?.dbusName)), ListView.Contain)

        background: Rectangle {
            color: Theme.bgSolid
            border.width: 1
            border.color: Theme.border
            radius: Theme.radiusSmall
        }

        contentItem: ListView {
            id: list
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.players
            Controls.ScrollIndicator.vertical: Controls.ScrollIndicator {
                active: list.count > 2
            }
            delegate: Rectangle {
                required property var modelData
                readonly property bool selected: root.activePlayer?.dbusName === modelData.dbusName
                width: list.width
                height: Theme.controlHeight
                color: selected ? Theme.withAlpha(Theme.accent, 0.12) : playerMouse.containsMouse ? Theme.surface2 : "transparent"
                border.width: selected ? 1 : 0
                border.color: Theme.accent
                radius: Theme.radiusSmall
                Text {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.cardPadding
                    anchors.rightMargin: Theme.cardPadding
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.identity || modelData.dbusName
                    textFormat: Text.PlainText
                    color: selected ? Theme.accent : Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                    elide: Text.ElideRight
                }
                MouseArea {
                    id: playerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.playerSelected(modelData);
                        menu.close();
                    }
                }
            }
        }
    }
}
