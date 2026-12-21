pragma Singleton

import QtQuick
import Quickshell
import "StylixTokens.js" as StylixTokens

// Colors, sizes and typography derived from NixOS/Home Manager Stylix tokens.
Singleton {
    id: root

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    function withAlpha(c, alpha) {
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }

    readonly property color base: StylixTokens.background
    readonly property color surfaceBase: StylixTokens.surface
    readonly property color ink: StylixTokens.foreground
    readonly property color mutedBase: StylixTokens.muted
    readonly property color accentBase: StylixTokens.accent
    readonly property color red: StylixTokens.red
    readonly property color orange: StylixTokens.orange
    readonly property color yellow: StylixTokens.yellow
    readonly property color green: StylixTokens.green
    readonly property color cyan: StylixTokens.cyan
    readonly property color blue: StylixTokens.blue
    readonly property color magenta: StylixTokens.magenta
    readonly property color purple: StylixTokens.purple

    readonly property real shellOpacity: StylixTokens.shellOpacity
    readonly property color bg: withAlpha(base, shellOpacity)
    readonly property color bgSolid: base
    readonly property color surface: surfaceBase
    readonly property color surface2: mix(surfaceBase, ink, 0.10)
    readonly property color border: mix(surfaceBase, ink, 0.16)
    readonly property color cardSurface: mix(surfaceBase, base, 0.18)
    readonly property color cardBorder: withAlpha(border, 0.55)
    readonly property color text: ink
    readonly property color subtext: mix(ink, mutedBase, 0.35)
    readonly property color muted: mutedBase
    readonly property color accent: accentBase
    readonly property color accentFg: (accentBase.r * 0.299 + accentBase.g * 0.587 + accentBase.b * 0.114) > 0.5 ? base : ink
    readonly property color rose: red
    readonly property color danger: red
    readonly property color warning: yellow
    readonly property color info: blue
    readonly property color link: cyan
    readonly property color selectionBg: accentBase
    readonly property color selectionFg: accentFg

    // Sizes
    readonly property int barHeight: 36
    readonly property int padding: 14
    readonly property int gap: 10
    readonly property int popupGap: 10
    readonly property int radius: StylixTokens.radius
    readonly property int radiusSmall: StylixTokens.radius

    // Typography
    readonly property string font: StylixTokens.fontFamily
    readonly property string iconFont: StylixTokens.iconFont
    readonly property int fontSize: 14
    readonly property int iconSize: 19
    readonly property int popupPadding: 14
    readonly property int sectionSpacing: 12
    readonly property int cardSpacing: 8
    readonly property int cardPadding: 8
    readonly property int rowSpacing: 6
    readonly property int compactSpacing: 4
    readonly property int labelSpacing: 2
    readonly property int popupMaxHeight: 560
    readonly property int popupInset: 12
    readonly property int controlCenterHeight: 586
    readonly property int quickToggleHeight: 72
    readonly property int controlHeight: 32
    readonly property int sectionLabelSize: 10

    // Motion
    readonly property int animFast: 120
    readonly property int animNormal: 160
    readonly property int animSlow: 180
    readonly property int animSlide: 220
}
