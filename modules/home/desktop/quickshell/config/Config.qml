pragma Singleton

import QtQuick
import Quickshell
import "StylixTokens.js" as StylixTokens

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string cacheDir: home + "/.cache/quickshell"

    // Bar
    readonly property bool barEnabled: true

    // Weather (Open-Meteo, no API key)
    readonly property bool weatherEnabled: true
    readonly property string weatherLat: ""
    readonly property string weatherLon: ""
    readonly property string weatherCity: ""
    readonly property int weatherRefreshMinutes: 30
    readonly property string weatherScript: StylixTokens.weatherScript
    readonly property string weatherCache: cacheDir + "/weather.json"

    // Host capabilities
    readonly property bool brightnessAvailable: StylixTokens.brightnessAvailable
    readonly property bool batteryAvailable: StylixTokens.batteryAvailable
}
