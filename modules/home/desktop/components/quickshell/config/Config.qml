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
    readonly property string weatherCache: cacheDir + "/weather.json"

    // Packaged service helpers
    readonly property string rfkill: StylixTokens.rfkill
    readonly property string bluetoothctl: StylixTokens.bluetoothctl
    readonly property string systemStatsScript: StylixTokens.systemStatsScript
    readonly property string gpuStatusScript: StylixTokens.gpuStatusScript
    readonly property string weatherScript: StylixTokens.weatherScript

    // Host capabilities
    readonly property bool brightnessAvailable: StylixTokens.brightnessAvailable
    readonly property bool powerProfilesEnabled: StylixTokens.powerProfilesEnabled
    readonly property bool batteryAvailable: StylixTokens.batteryAvailable

    // Notifications
    readonly property string notifPosition: "top-right"
    readonly property int notifTimeout: 5000
    readonly property int notifMaxPopups: 4
    readonly property int notifWidth: 360
    readonly property string notifStateFile: cacheDir + "/notif-dnd"
}
