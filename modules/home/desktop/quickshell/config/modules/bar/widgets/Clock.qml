import QtQuick
import qs.services
import qs.core

Text {
    text: Time.formattedTime
    color: Theme.foreground
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
}
