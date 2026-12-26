import QtQuick
import QtQuick.Templates as T
import qs.core

T.Button {
    id: root

    property string glyph: ""

    horizontalPadding: Theme.spacing.lg
    verticalPadding: Theme.spacing.md
    implicitWidth: glyph ? implicitHeight : Math.max(implicitHeight, contentItem.implicitWidth + 2 * horizontalPadding)
    implicitHeight: Theme.font.lg + 2 * verticalPadding
    hoverEnabled: true
    opacity: enabled ? 1 : 0.5

    background: Rectangle {
        color: root.down ? Theme.selected : root.hovered ? Theme.highlight : Theme.surface
        border.color: root.visualFocus ? Theme.accent : Theme.border
    }

    contentItem: StyledText {
        text: root.glyph || root.text
        textFormat: Text.PlainText
        color: Theme.foreground
        font.pixelSize: Theme.font.sm
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        transform: Translate {
            x: !root.glyph ? 0 : (metrics.advanceWidth - metrics.tightBoundingRect.width) / 2 - metrics.tightBoundingRect.x
        }

        TextMetrics {
            id: metrics

            font: root.contentItem.font
            text: root.glyph
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
