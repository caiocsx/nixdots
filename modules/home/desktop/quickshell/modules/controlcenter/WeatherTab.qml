pragma ComponentBehavior: Bound

import QtQuick
import "../../utils/Format.js" as Format
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography
import "weather"

ColumnLayout {
    id: root

    readonly property bool showWeather: Config.weatherEnabled && Weather.available
    readonly property bool hasSun: showWeather && !!Weather.today?.sunrise && !!Weather.today?.sunset
    readonly property bool hasHours: showWeather && Weather.nextHours.length > 0

    onVisibleChanged: if (visible && Config.weatherEnabled && !Weather.available)
        Weather.refresh()

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.sectionSpacing

    CurrentWeather {
        showWeather: root.showWeather
    }
    WeatherMetrics {
        showWeather: root.showWeather
    }
    SolarProgress {
        visible: root.hasSun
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
                temperatures: Format.temperature(modelData.temp)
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
                temperatures: Format.temperature(modelData.max) + " / " + Format.temperature(modelData.min)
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
