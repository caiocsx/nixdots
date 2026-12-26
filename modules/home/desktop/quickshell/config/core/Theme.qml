pragma Singleton

import Quickshell
import QtQuick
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

    readonly property color border: mix(background, foreground, 0.12)
    readonly property color highlight: mix(surface, foreground, 0.08)
    readonly property color selected: mix(background, accent, 0.15)

    readonly property QtObject font: QtObject {
        readonly property string family: Tokens.fontFamily

        readonly property int xs: 10
        readonly property int sm: 12
        readonly property int md: 14
        readonly property int lg: 16
        readonly property int xl: 18
        readonly property int xxl: 22
        readonly property int xxxl: 24
    }

    readonly property QtObject spacing: QtObject {
        readonly property int xs: 2
        readonly property int sm: 4
        readonly property int md: 6
        readonly property int lg: 8
        readonly property int xl: 12
        readonly property int xxl: 16
    }

    readonly property QtObject animation: QtObject {
        readonly property int fast: 120
        readonly property int normal: 150
        readonly property int easing: Easing.OutCubic
    }

    function mix(a: color, b: color, t: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
    }

    function withAlpha(c: color, alpha: real): color {
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }
}
