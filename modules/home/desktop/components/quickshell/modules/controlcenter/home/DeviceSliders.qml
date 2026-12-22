import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.modules.controlcenter

RowLayout {
    Layout.fillWidth: true
    spacing: Theme.cardSpacing
    ControlCard {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: Theme.quickToggleHeight
        ValueSlider {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.popupPadding
            anchors.verticalCenter: parent.verticalCenter
            label: Audio.muted ? "Audio · muted" : "Audio"
            suffix: "%"
            value: Math.round(Audio.volume * 100)
            enabled: !!Audio.sink?.audio
            onMoved: v => Audio.setVolume(v / 100)
        }
    }
    ControlCard {
        visible: Config.brightnessAvailable && Brightness.available
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: Theme.quickToggleHeight
        ValueSlider {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.popupPadding
            anchors.verticalCenter: parent.verticalCenter
            label: "Brightness"
            suffix: "%"
            from: Brightness.minPercent
            value: Math.max(from, Math.round(Brightness.value * 100))
            onMoved: v => Brightness.setValue(v / 100)
        }
    }
}
