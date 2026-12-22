pragma ComponentBehavior: Bound

import QtQuick
import "../../../utils/Format.js" as Format
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography
import qs.modules.controlcenter

GridLayout {
    id: root
    required property bool showWeather
    function uvColor(value) {
        if (value == null)
            return Theme.muted;
        return value < 3 ? Theme.green : value < 6 ? Theme.yellow : value < 8 ? Theme.orange : value < 11 ? Theme.rose : Theme.purple;
    }

    Layout.fillWidth: true
    columns: 3
    columnSpacing: Theme.cardSpacing
    rowSpacing: Theme.cardSpacing
    Repeater {
        model: [
            {
                label: "FEELS LIKE",
                value: Format.temperature(Weather.feels)
            },
            {
                label: "HUMIDITY",
                value: Weather.humidity + "%"
            },
            {
                label: "WIND",
                value: Math.round(Weather.wind) + " km/h"
            },
            {
                label: "UV INDEX",
                value: Weather.uv == null ? "—" : Weather.uv.toFixed(1),
                tint: root.uvColor(Weather.uv)
            },
            {
                label: "PRECIP TODAY",
                value: Weather.today?.precipitation == null ? "—" : Weather.today.precipitation.toFixed(1) + " mm"
            },
            {
                label: "CLOUD COVER",
                value: Weather.clouds == null ? "—" : Weather.clouds + "%"
            }
        ]
        ControlCard {
            required property var modelData
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: metric.implicitHeight + 2 * Theme.cardPadding
            ColumnLayout {
                id: metric
                anchors.fill: parent
                anchors.margins: Theme.cardPadding
                spacing: Theme.compactSpacing
                SectionHeader {
                    text: modelData.label
                    font.pixelSize: 9
                }
                StyledText {
                    text: root.showWeather ? modelData.value : "—"
                    color: modelData.tint ?? Theme.text
                    font.pixelSize: 13
                    font.bold: true
                }
            }
        }
    }
}
