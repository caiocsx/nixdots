pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: Math.min(1, sink?.audio?.volume ?? 0)
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: Math.min(1, source?.audio?.volume ?? 0)
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property bool hasMic: !!source?.audio

    PwObjectTracker {
        objects: [root.sink, root.source].filter(Boolean)
    }

    readonly property var devices: Pipewire.nodes.values.filter(node => !node.isStream && node.audio)
    readonly property var sinks: devices.filter(node => node.isSink)
    readonly property var sources: devices.filter(node => !node.isSink)

    function setVolume(value) {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(1, value));
    }

    function setMicVolume(value) {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, value));
    }

    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function toggleMicMute() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }

    function setDefault(node, isSink) {
        if (isSink)
            Pipewire.preferredDefaultAudioSink = node;
        else
            Pipewire.preferredDefaultAudioSource = node;
    }
}
