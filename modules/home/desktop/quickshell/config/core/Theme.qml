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

    readonly property int barHeight: 36
    readonly property int radius: Tokens.radius
    readonly property int spacing: 12

    readonly property string fontFamily: Tokens.fontFamily
    readonly property int fontSize: 14
    readonly property int iconSize: 16
}
