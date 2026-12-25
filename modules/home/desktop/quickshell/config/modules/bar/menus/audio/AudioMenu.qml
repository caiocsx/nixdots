import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services

ColumnLayout {
    width: 320
    spacing: Theme.spacing.xl

    AudioControl {
        title: "Output"
        channel: Services.Audio.output
        icon: Icons.volumeIcon(channel.volume, channel.muted)
        deviceIcon: Icons.speaker
    }

    Rectangle {
        visible: input.visible
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.border
    }

    AudioControl {
        id: input

        title: "Input"
        channel: Services.Audio.input
        icon: channel.muted ? Icons.microphoneMuted : Icons.microphone
        deviceIcon: Icons.microphone
        visible: channel.available || channel.devices.length > 0
    }
}
