pragma Singleton

import Quickshell

Singleton {
    readonly property string notification: "󱅫"
    readonly property string notificationNone: "󰂜"
    readonly property string notificationDnd: "󰂠"
    readonly property string notificationDndNone: "󰪓"
    readonly property string notificationInhibited: "󰂛"
    readonly property string notificationInhibitedNone: "󰪑"

    readonly property list<string> volumeLevels: ["", "", ""]
    readonly property string volumeZero: ""
    readonly property string volumeMuted: ""
    readonly property string speaker: "󰓃"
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

    readonly property string trash: ""
    readonly property string lock: "󰌾"
    readonly property string eye: "󰈈"
    readonly property string eyeOff: "󰈉"
    readonly property string chevronDown: "󰅀"
    readonly property string chevronLeft: "󰅁"
    readonly property string chevronRight: "󰅂"
    readonly property string check: ""
    readonly property string close: ""

    function wifiIcon(strength: real): string {
        return wifiLevels[Math.round(strength * (wifiLevels.length - 1))];
    }

    function networkIcon(wired: bool, enabled: bool, strength: real): string {
        if (wired)
            return ethernet;
        return enabled ? wifiIcon(strength) : wifiOff;
    }

    function bluetoothIcon(available: bool, enabled: bool, connected: bool): string {
        if (!available)
            return bluetoothNoController;
        if (!enabled)
            return bluetoothOff;
        return connected ? bluetoothConnected : bluetooth;
    }

    function volumeIcon(volume: real, muted: bool): string {
        if (muted)
            return volumeMuted;
        if (volume <= 0)
            return volumeZero;

        const index = Math.floor(volume * volumeLevels.length);
        return volumeLevels[Math.min(index, volumeLevels.length - 1)];
    }
}
