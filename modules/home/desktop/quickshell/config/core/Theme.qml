pragma Singleton

import QtQuick
import Quickshell
import "theme.js" as Tokens

Singleton {
    readonly property color background: Tokens.background
    readonly property color surface: Tokens.surface
    readonly property color foreground: Tokens.foreground
    readonly property color muted: Tokens.muted
    readonly property color accent: Tokens.accent
    readonly property color red: Tokens.red
    readonly property color yellow: Tokens.yellow
    readonly property color green: Tokens.green

    readonly property QtObject font: QtObject {
        readonly property string family: Tokens.fontFamily

        readonly property int xs: 10
        readonly property int sm: 12
        readonly property int md: 14
        readonly property int lg: 16
        readonly property int xl: 18
        readonly property int xxl: 22
    }

    readonly property QtObject spacing: QtObject {
        readonly property int xs: 4
        readonly property int sm: 6
        readonly property int md: 8
        readonly property int lg: 12
        readonly property int xl: 16
    }

    readonly property QtObject animation: QtObject {
        readonly property int fast: 120
        readonly property int normal: 150
        readonly property int easing: Easing.OutCubic
    }

    function withAlpha(c: color, alpha: real): color {
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }
}
