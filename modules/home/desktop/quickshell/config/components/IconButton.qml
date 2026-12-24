import QtQuick
import qs.core

ButtonBase {
    property alias icon: glyph.text
    property alias iconColor: glyph.color
    property alias iconSize: glyph.font.pixelSize

    padding: Theme.spacing.sm
    implicitWidth: implicitHeight
    implicitHeight: Math.max(glyph.implicitWidth, glyph.implicitHeight) + 2 * padding

    Icon {
        id: glyph
    }
}
