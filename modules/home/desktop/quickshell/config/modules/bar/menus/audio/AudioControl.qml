pragma ComponentBehavior: Bound

import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services
import qs.components

ColumnLayout {
    id: root

    required property string title
    required property string icon
    required property string deviceIcon
    required property Services.Audio.Channel channel

    Layout.fillWidth: true
    spacing: Theme.spacing.lg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing.xl
        enabled: root.channel.available
        opacity: enabled ? 1 : 0.5

        Icon {
            Layout.preferredWidth: 36
            text: root.icon
            color: root.channel.muted ? Theme.red : Theme.accent
            font.pixelSize: Theme.font.xxxl
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.xs

            StyledText {
                text: root.title.toUpperCase()
                font.pixelSize: Theme.font.sm
                font.bold: true
                font.letterSpacing: 1
            }

            StyledText {
                Layout.fillWidth: true
                text: !root.channel.available ? "Unavailable" : root.channel.muted ? "Muted" : root.channel.volumePercent + "%"
                font.pixelSize: Theme.font.sm
                color: Theme.muted
                elide: Text.ElideRight
            }
        }

        Toggle {
            checked: root.channel.available && !root.channel.muted
            Accessible.name: root.title

            onToggled: root.channel.toggleMute()
        }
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
