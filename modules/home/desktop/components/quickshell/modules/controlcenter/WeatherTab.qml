import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
    id: root

    readonly property bool showWeather: Config.weatherEnabled && Weather.available
    readonly property bool hasSun: showWeather && !!Weather.today?.sunrise && !!Weather.today?.sunset
    readonly property bool hasHours: showWeather && Weather.nextHours.length > 0
    readonly property string updateLabel: {
        if (Weather.loading)
            return "Updating…";
        if (!Weather.updated)
            return "";
        const stamp = Weather.updated;
        const day = stamp.slice(0, 10) === Weather.localTime.slice(0, 10) ? "" : stamp.slice(5, 10) + " ";
        return (Weather.error ? "Cached " : "Updated ") + day + stamp.slice(11, 16);
    }

    function temperature(value) {
        return value == null ? "—" : Math.round(value) + "°";
    }

    function uvColor(value) {
        if (value == null)
            return Theme.muted;
        return value < 3 ? Theme.green : value < 6 ? Theme.yellow : value < 8 ? Theme.orange : value < 11 ? Theme.rose : Theme.purple;
    }

    onVisibleChanged: if (visible && Config.weatherEnabled && !Weather.available)
        Weather.refresh()

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.sectionSpacing

    ControlCard {
        Layout.fillWidth: true
        implicitHeight: header.implicitHeight + 2 * Theme.gap
        RowLayout {
            id: header
            anchors.fill: parent
            anchors.margins: Theme.gap
            spacing: Theme.sectionSpacing
            Text {
                text: root.showWeather ? Weather.icon : String.fromCodePoint(0xF0590)
                color: Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 42
                opacity: Weather.loading ? 0.5 : 1
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.compactSpacing
                Text {
                    Layout.fillWidth: true
                    text: root.showWeather ? Weather.description : (Weather.loading ? "Loading weather…" : "Weather unavailable")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: [Weather.city, root.updateLabel].filter(Boolean).join("  ·  ")
                    color: Weather.error ? Theme.warning : Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
            Text {
                text: root.showWeather ? root.temperature(Weather.temp) : "—"
                color: Theme.text
                font.family: Theme.font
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

    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: Theme.cardSpacing
        rowSpacing: Theme.cardSpacing
        Repeater {
            model: [
                {label: "FEELS LIKE", value: root.temperature(Weather.feels)},
                {label: "HUMIDITY", value: Weather.humidity + "%"},
                {label: "WIND", value: Math.round(Weather.wind) + " km/h"},
                {label: "UV INDEX", value: Weather.uv == null ? "—" : Weather.uv.toFixed(1), tint: root.uvColor(Weather.uv)},
                {label: "PRECIP TODAY", value: Weather.today?.precipitation == null ? "—" : Weather.today.precipitation.toFixed(1) + " mm"},
                {label: "CLOUD COVER", value: Weather.clouds == null ? "—" : Weather.clouds + "%"}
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
                    Text {
                        text: root.showWeather ? modelData.value : "—"
                        color: modelData.tint ?? Theme.text
                        font.family: Theme.font
                        font.pixelSize: 13
                        font.bold: true
                    }
                }
            }
        }
    }

    RowLayout {
        visible: root.hasSun
        Layout.fillWidth: true
        spacing: Theme.sectionSpacing
        SectionHeader {
            text: "SUNRISE " + (Weather.today?.sunrise?.slice(11, 16) ?? "")
        }
        Rectangle {
            id: track
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Theme.border
            Rectangle {
                height: parent.height
                width: parent.width * Weather.solarProgress
                radius: parent.radius
                color: Theme.yellow
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: (track.width - width) * Weather.solarProgress
                width: 10
                height: width
                radius: width / 2
                color: Theme.yellow
            }
        }
        SectionHeader {
            text: "SUNSET " + (Weather.today?.sunset?.slice(11, 16) ?? "")
        }
    }

    component ForecastCard: ControlCard {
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
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: card.title
                color: card.today ? Theme.text : Theme.muted
                font.family: Theme.font
                font.pixelSize: 11
                font.bold: card.today
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: card.forecast.code == null ? "—" : Weather.iconFor(card.forecast.code, !card.hourly || card.forecast.day)
                color: Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: card.hourly ? 19 : 23
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: card.temperatures
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 11
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                readonly property var rain: card.forecast.rain
                text: rain == null ? "—" : rain + (card.hourly ? "%" : "% rain")
                color: rain == null || rain < 30 ? Theme.muted : rain < 60 ? Theme.blue : Theme.rose
                font.family: Theme.font
                font.pixelSize: 10
            }
        }
    }

    SectionHeader {
        visible: root.hasHours
        text: "NEXT HOURS"
    }
    RowLayout {
        visible: root.hasHours
        Layout.fillWidth: true
        spacing: Theme.cardSpacing
        Repeater {
            model: Weather.nextHours
            ForecastCard {
                required property var modelData
                hourly: true
                forecast: modelData
                title: modelData.time.slice(11, 16)
                temperatures: root.temperature(modelData.temp)
            }
        }
    }

    SectionHeader {
        text: "5-DAY FORECAST"
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing
        visible: root.showWeather && Weather.daily.length > 0
        Repeater {
            model: Weather.daily.slice(0, 5)
            ForecastCard {
                required property var modelData
                forecast: modelData
                today: modelData.day === Weather.today?.day
                title: today ? "Today" : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][modelData.date.getDay()]
                temperatures: root.temperature(modelData.max) + " / " + root.temperature(modelData.min)
            }
        }
    }
    Text {
        Layout.fillWidth: true
        visible: !Weather.loading && (!root.showWeather || Weather.daily.length === 0 || !!Weather.error)
        text: Weather.error ? (root.showWeather ? "Update failed. Showing cached weather." : "Update failed. Use refresh to retry.") : "Forecast unavailable"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
        wrapMode: Text.Wrap
    }
}
