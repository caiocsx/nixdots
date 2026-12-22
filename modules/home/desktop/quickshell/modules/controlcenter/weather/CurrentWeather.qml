import QtQuick
import "../../../utils/Format.js" as Format
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    id: root
    required property bool showWeather
    readonly property string updateLabel: {
        if (Weather.loading)
            return "Updating…";
        if (!Weather.updated)
            return "";
        const stamp = Weather.updated;
        const day = stamp.slice(0, 10) === Weather.localTime.slice(0, 10) ? "" : stamp.slice(5, 10) + " ";
        return (Weather.error ? "Cached " : "Updated ") + day + stamp.slice(11, 16);
    }

    Layout.fillWidth: true
    implicitHeight: header.implicitHeight + 2 * Theme.gap
    RowLayout {
        id: header
        anchors.fill: parent
        anchors.margins: Theme.gap
        spacing: Theme.sectionSpacing
        IconText {
            text: root.showWeather ? Weather.icon : String.fromCodePoint(0xF0590)
            color: Theme.accent
            font.pixelSize: 42
            opacity: Weather.loading ? 0.5 : 1
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.compactSpacing
            StyledText {
                Layout.fillWidth: true
                text: root.showWeather ? Weather.description : (Weather.loading ? "Loading weather…" : "Weather unavailable")
                font.bold: true
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: [Weather.city, root.updateLabel].filter(Boolean).join("  ·  ")
                color: Weather.error ? Theme.warning : Theme.muted
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
        StyledText {
            text: root.showWeather ? Format.temperature(Weather.temp) : "—"
            font.pixelSize: 34
            font.bold: true
        }
        TextButton {
            text: Icons.refresh
            enabled: Config.weatherEnabled && !Weather.loading
            onClicked: Weather.refresh()
        }
    }
}
