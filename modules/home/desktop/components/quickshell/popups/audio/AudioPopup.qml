import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
    spacing: 10

    function refresh() {
        Audio.refresh();
    }

    function prettyAudioName(name, isSource) {
        const n = String(name || "");
        if (/Ryzen HD Audio Controller|Family 17h.*HD Audio|HD-Audio Generic.*Analog|HDA.*Analog/i.test(n))
            return isSource ? "Analog Input" : "Analog Output";
        if (/HDMI|DisplayPort|Digital Stereo.*HDMI|Graphics Card.*Digital/i.test(n))
            return isSource ? "HDMI Input" : "HDMI Output";
        if (/Analog/i.test(n) && /Audio Controller|HD Audio/i.test(n))
            return isSource ? "Analog Input" : "Analog Output";
        return n;
    }

    ValueSlider {
        from: 0
        to: 100
        value: Math.round(Audio.volume * 100)
        label: "Output"
        suffix: "%"
        onMoved: v => Audio.setVolume(v / 100)
    }

    ToggleButton {
        icon: Icons.volumeForLevel(Audio.volume, Audio.muted)
        label: "Output audio"
        statusText: Audio.muted ? "MUTED" : "ACTIVE"
        checked: !Audio.muted
        dangerWhenOff: true
        onClicked: Audio.toggleMute()
    }

    Repeater {
        model: Audio.sinks
        ListRow {
            icon: Icons.speaker
            title: prettyAudioName(modelData.name, false)
            sub: modelData.isDefault ? "Default output" : "Output"
            active: modelData.isDefault
            onClicked: Audio.setDefault(modelData, true)
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: Audio.hasMic || Audio.sources.length > 0
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.border
        }

        ValueSlider {
            from: 0
            to: 100
            value: Math.round(Audio.micVolume * 100)
            label: "Microphone"
            suffix: "%"
            onMoved: v => Audio.setMicVolume(v / 100)
        }

        ToggleButton {
            icon: Audio.micMuted ? Icons.micOff : Icons.mic
            label: "Microphone"
            statusText: Audio.micMuted ? "MUTED" : "ACTIVE"
            checked: !Audio.micMuted
            dangerWhenOff: true
            onClicked: Audio.toggleMicMute()
        }

        Repeater {
            model: Audio.sources
            ListRow {
                icon: Icons.mic
                title: prettyAudioName(modelData.name, true)
                sub: modelData.isDefault ? "Default input" : "Input"
                active: modelData.isDefault
                onClicked: Audio.setDefault(modelData, false)
            }
        }
    }
}
