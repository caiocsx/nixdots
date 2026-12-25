pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQml

Singleton {
    id: root

    component Channel: QtObject {
        id: channel

        required property PwNode current
        required property list<PwNode> devices

        readonly property bool available: !!current?.audio
        readonly property real volume: current?.audio?.volume ?? 0
        readonly property int volumePercent: Math.round(volume * 100)
        readonly property bool muted: current?.audio?.muted ?? false

        readonly property PwObjectTracker tracker: PwObjectTracker {
            objects: [channel.current]
        }

        function deviceName(node: PwNode): string {
            return node.nickname || node.description || node.name;
        }

        function selectDevice(node: PwNode): void {
            if (node.isSink)
                Pipewire.preferredDefaultAudioSink = node;
            else
                Pipewire.preferredDefaultAudioSource = node;
        }

        function setVolume(value: real): void {
            if (available)
                current.audio.volume = Math.max(0, Math.min(1, value));
        }

        function toggleMute(): void {
            if (available)
                current.audio.muted = !muted;
        }
    }

    readonly property list<PwNode> devices: Pipewire.nodes.values.filter(node => !node.isStream && node.audio)

    readonly property Channel output: Channel {
        current: Pipewire.defaultAudioSink
        devices: root.devices.filter(node => node.isSink)
    }

    readonly property Channel input: Channel {
        current: Pipewire.defaultAudioSource
        devices: root.devices.filter(node => !node.isSink)
    }
}
