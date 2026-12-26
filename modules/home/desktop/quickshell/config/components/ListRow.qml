import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core

T.ItemDelegate {
    id: root

    property string glyph: ""
    property alias title: root.text
    property string subtitle: ""
    property string trailing: ""
    property bool active: false

    Layout.fillWidth: true
    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    horizontalPadding: Theme.spacing.xl
    verticalPadding: Theme.spacing.lg
    hoverEnabled: true
    opacity: enabled ? 1 : 0.5
    Accessible.description: subtitle

    background: Rectangle {
        color: root.active ? Theme.selected : (root.hovered || root.activeFocus) ? Theme.highlight : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Theme.animation.normal
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: root.active
            width: 2
            height: root.activeFocus ? 26 : 18
            color: Theme.accent

            Behavior on height {
                NumberAnimation {
                    duration: Theme.animation.fast
                }
            }
        }
    }

    contentItem: RowLayout {
        spacing: Theme.spacing.xl

        Icon {
            visible: root.glyph !== ""
            text: root.glyph
            color: root.activeFocus ? Theme.accent : Theme.muted
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.xs

            StyledText {
                Layout.fillWidth: true
                text: root.title
                textFormat: Text.PlainText
                font.pixelSize: Theme.font.sm
                color: root.activeFocus ? Theme.accent : Theme.foreground
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                textFormat: Text.PlainText
                font.pixelSize: Theme.font.xs
                color: Theme.muted
                elide: Text.ElideRight
            }
        }

        StyledText {
            Layout.maximumWidth: root.availableWidth / 3
            visible: text !== ""
            text: root.trailing
            textFormat: Text.PlainText
            font.pixelSize: Theme.font.sm
            color: Theme.muted
            elide: Text.ElideRight
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
