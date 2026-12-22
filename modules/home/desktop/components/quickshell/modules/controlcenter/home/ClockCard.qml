import qs.state
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: Math.max(122, clockInfo.implicitHeight + 2 * Theme.popupPadding)
    ColumnLayout {
        id: clockInfo
        anchors.fill: parent
        anchors.margins: Theme.popupPadding
        spacing: Theme.compactSpacing
        StyledText {
            text: Qt.formatDateTime(ShellState.clock.date, "HH:mm:ss")
            font.pixelSize: 26
            font.bold: true
        }
        StyledText {
            Layout.fillWidth: true
            text: Qt.formatDate(ShellState.clock.date, "dddd, d MMMM yyyy")
            color: Theme.subtext
            font.pixelSize: 11
            elide: Text.ElideRight
        }
        Text {
            text: Config.weatherEnabled && Weather.available ? Weather.icon + " " + Math.round(Weather.temp) + "°C · " + Weather.description : "Weather unavailable"
            color: Theme.accent
            font.family: Config.weatherEnabled && Weather.available ? Theme.iconFont : Theme.font
            font.pixelSize: 12
        }
    }
}
