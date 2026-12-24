pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    readonly property bool hasOutput: !!sink?.audio
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property int volumePercent: Math.round(volume * 100)
    readonly property bool muted: sink?.audio?.muted ?? false

    readonly property bool hasMic: !!source?.audio
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property int micVolumePercent: Math.round(micVolume * 100)
    readonly property bool micMuted: source?.audio?.muted ?? false

    function setVolume(value: real): void {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(1, value));
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function setMicVolume(value: real): void {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, value));
    }

    function toggleMicMute(): void {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }
}
