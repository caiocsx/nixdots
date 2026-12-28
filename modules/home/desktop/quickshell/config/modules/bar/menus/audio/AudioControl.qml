pragma ComponentBehavior: Bound

import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services
import qs.components
import qs.modules.bar.menus.components

ColumnLayout {
    id: root

    required property string title
    required property string icon
    required property string deviceIcon
    required property Services.Audio.Channel channel

    Layout.fillWidth: true
    spacing: Theme.spacing.lg

    ControlHeader {
        enabled: root.channel.available
        icon: root.icon
        iconColor: root.channel.muted ? Theme.red : Theme.accent
        title: root.title
        status: !root.channel.available ? "Unavailable" : root.channel.muted ? "Muted" : root.channel.volumePercent + "%"
        checked: root.channel.available && !root.channel.muted
        accessibleName: root.title

        onToggled: root.channel.toggleMute()
    }

    Slider {
        enabled: root.channel.available
        label: root.title + " volume"
        showHeader: false
        to: 1
        stepSize: 0.01
        value: root.channel.volume
        fillColor: root.channel.muted ? Theme.muted : Theme.accent

        onMoved: value => root.channel.setVolume(value)
    }

    ListView {
        id: devices

        readonly property int maxHeight: 184

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, maxHeight)
        visible: count > 0
        activeFocusOnTab: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.channel.devices

        delegate: ListRow {
            required property PwNode modelData

            width: devices.width
            glyph: root.deviceIcon
            title: root.channel.deviceName(modelData)
            subtitle: active ? "Default " + root.title.toLowerCase() : ""
            active: modelData === root.channel.current

            onClicked: root.channel.selectDevice(modelData)
        }
    }
}
