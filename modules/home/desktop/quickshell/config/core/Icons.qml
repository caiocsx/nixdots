pragma Singleton

import Quickshell

Singleton {
    readonly property string notification: "󱅫"
    readonly property string notificationNone: "󰂜"
    readonly property string notificationDnd: "󰂠"
    readonly property string notificationDndNone: "󰪓"
    readonly property string notificationInhibited: "󰂛"
    readonly property string notificationInhibitedNone: "󰪑"

    readonly property list<string> volumeLevels: ["", "", "", ""]
    readonly property string volumeMuted: ""
    readonly property string microphone: "󰍬"
    readonly property string microphoneMuted: "󰍭"

    readonly property list<string> brightnessLevels: ["󰃞", "󰃝", "󰃟", "󰃠"]

    readonly property string bluetooth: "󰂯"
    readonly property string bluetoothOff: "󰂲"
    readonly property string bluetoothConnected: "󰂱"
    readonly property string bluetoothNoController: "󰂳"

    readonly property list<string> wifiLevels: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]
    readonly property string wifiOff: "󰤭"
    readonly property string ethernet: "󰈀"

    readonly property list<string> batteryLevels: ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
    readonly property list<string> batteryChargingLevels: ["󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]
    readonly property string batteryCharging: "󰂄"
    readonly property string batteryCritical: "󰂃"
}
