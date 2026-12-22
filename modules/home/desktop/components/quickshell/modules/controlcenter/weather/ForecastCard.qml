import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    id: card
    required property string title
    required property string temperatures
    required property var forecast
    property bool hourly: false
    property bool today: false
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: values.implicitHeight + 2 * Theme.cardPadding

    ColumnLayout {
        id: values
        anchors.centerIn: parent
        spacing: Theme.compactSpacing
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: card.title
            color: card.today ? Theme.text : Theme.muted
            font.pixelSize: 11
            font.bold: card.today
        }
        IconText {
            Layout.alignment: Qt.AlignHCenter
            text: card.forecast.code == null ? "—" : Weather.iconFor(card.forecast.code, !card.hourly || card.forecast.day)
            color: Theme.accent
            font.pixelSize: card.hourly ? 19 : 23
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: card.temperatures
            font.pixelSize: 11
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            readonly property var rain: card.forecast.rain
            text: rain == null ? "—" : rain + (card.hourly ? "%" : "% rain")
            color: rain == null || rain < 30 ? Theme.muted : rain < 60 ? Theme.blue : Theme.rose
            font.pixelSize: 10
        }
    }
}
