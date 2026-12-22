import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    id: card
    required property string icon
    required property string title
    required property string subtitle
    required property real ratio
    property bool available: true
    readonly property color tint: ratio >= 0.9 ? Theme.rose : ratio >= 0.8 ? Theme.yellow : Theme.accent

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 190
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.popupPadding
        spacing: Theme.gap
        RowLayout {
            spacing: Theme.cardSpacing
            IconText {
                text: card.icon
                color: Theme.accent
            }
            SectionHeader {
                text: card.title
                font.pixelSize: 12
                color: Theme.subtext
            }
        }
        StyledText {
            Layout.fillHeight: true
            verticalAlignment: Text.AlignVCenter
            text: card.available ? Math.round(card.ratio * 100) + "%" : "—"
            font.pixelSize: 32
            font.bold: true
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            color: Theme.border
            Rectangle {
                width: card.available ? parent.width * Math.max(0, Math.min(1, card.ratio)) : 0
                height: parent.height
                color: card.tint
            }
        }
        StyledText {
            Layout.fillWidth: true
            text: card.subtitle
            font.pixelSize: 12
            color: Theme.subtext
            elide: Text.ElideRight
        }
    }
}
