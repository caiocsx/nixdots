import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.config
import qs.services

Rectangle {
    id: card

    required property var notif
    property bool compact: false
    property int refreshTick: 0

    signal expired

    readonly property bool critical: notif && notif.urgency === NotificationUrgency.Critical
    readonly property int timeout: !notif ? 0 : notif.expireTimeout > 0 ? Math.round(notif.expireTimeout * 1000) : critical ? 0 : Config.notifTimeout
    property real progress: 1

    readonly property string image: notif ? Notifications.iconSource(notif.image) : ""
    readonly property string appIcon: notif ? Notifications.iconSource(notif.appIcon) : ""

    implicitHeight: col.implicitHeight + (compact ? 16 : 20)
    radius: Theme.radiusSmall
    color: hover.hovered ? Theme.surface2 : Theme.surface
    border.width: 1
    border.color: critical ? Theme.danger : (hover.hovered ? Theme.border : Theme.border)
    clip: true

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

    HoverHandler {
        id: hover
    }

    NumberAnimation on progress {
        id: countdown
        running: !card.compact && card.timeout > 0
        paused: hover.hovered
        from: 1
        to: 0
        duration: Math.max(1, card.timeout)
        onFinished: card.expired()
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
                Notifications.dismiss(card.notif);
            else
                Notifications.activate(card.notif);
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: compact ? 10 : 12
        spacing: compact ? 8 : 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Item {
                Layout.preferredWidth: compact ? 32 : 36
                Layout.preferredHeight: compact ? 32 : 36
                Layout.alignment: Qt.AlignTop

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusSmall
                    color: Theme.bg
                    border.width: 1
                    border.color: Theme.border
                    visible: card.image === "" && card.appIcon === ""

                    Text {
                        anchors.centerIn: parent
                        text: Icons.bell
                        color: Theme.accent
                        font.family: Theme.iconFont
                        font.pixelSize: compact ? 16 : 18
                    }
                }

                ClippingRectangle {
                    anchors.fill: parent
                    radius: Theme.radiusSmall
                    color: "transparent"
                    visible: card.image !== ""

                    Image {
                        anchors.fill: parent
                        source: card.image
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                IconImage {
                    visible: card.image === "" && card.appIcon !== ""
                    anchors.fill: parent
                    anchors.margins: 4
                    source: card.appIcon
                }

                IconImage {
                    visible: card.image !== "" && card.appIcon !== ""
                    width: 14
                    height: 14
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: -3
                    source: card.appIcon
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: card.notif ? (card.notif.appName || "") : ""
                        color: Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 10
                        font.letterSpacing: 0.5
                        font.capitalization: Font.AllUppercase
                        elide: Text.ElideRight
                    }

                    Text {
                        text: card.notif ? (card.refreshTick, Notifications.ago(card.notif.id)) : ""
                        color: Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 10
                    }

                    Text {
                        text: Icons.close
                        color: closeMouse.containsMouse ? Theme.text : Theme.muted
                        font.family: Theme.iconFont
                        font.pixelSize: 12
                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifications.dismiss(card.notif)
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: card.notif ? card.notif.summary : ""
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: compact ? 12 : Theme.fontSize - 1
                    font.bold: true
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: card.notif ? card.notif.body : ""
                    textFormat: Text.StyledText
                    color: Theme.subtext
                    linkColor: Theme.link
                    font.family: Theme.font
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                    maximumLineCount: compact ? 3 : 4
                    elide: Text.ElideRight
                    onLinkActivated: link => Qt.openUrlExternally(link)
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.leftMargin: compact ? 42 : 46
            spacing: 6
            visible: actionRepeater.count > 0

            Repeater {
                id: actionRepeater
                model: Notifications.actionsOf(card.notif).filter(a => a.identifier !== "default")

                Rectangle {
                    required property var modelData
                    radius: Theme.radiusSmall
                    color: actionMouse.containsMouse ? Theme.surface2 : "transparent"
                    border.width: 1
                    border.color: Theme.border
                    implicitWidth: actionText.implicitWidth + 14
                    implicitHeight: actionText.implicitHeight + 8

                    Text {
                        id: actionText
                        anchors.centerIn: parent
                        text: modelData.text
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.invoke(card.notif, modelData)
                    }
                }
            }
        }
    }

    Rectangle {
        visible: !card.compact && card.timeout > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 2
        color: "transparent"

        Rectangle {
            height: parent.height
            width: parent.width * card.progress
            color: card.critical ? Theme.danger : Theme.accent
            opacity: 0.85
        }
    }
}
