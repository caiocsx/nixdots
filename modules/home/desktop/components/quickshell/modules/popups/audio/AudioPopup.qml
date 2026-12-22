import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.containers
import qs.components.typography

ColumnLayout {
    spacing: Theme.sectionSpacing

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

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap

            Text {
                text: Icons.volumeForLevel(Audio.volume, Audio.muted)
                color: Audio.muted ? Theme.danger : Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 24
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.labelSpacing
                SectionHeader {
                    Layout.fillWidth: true
                    text: "OUTPUT"
                }
                Text {
                    Layout.fillWidth: true
                    text: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            MiniToggle {
                checked: !Audio.muted
                onToggled: Audio.toggleMute()
            }
        }

        ValueSlider {
            from: 0
            to: 100
            value: Math.round(Audio.volume * 100)
            label: "Output"
            suffix: "%"
            showHeader: false
            onMoved: v => Audio.setVolume(v / 100)
        }
    }

    Repeater {
        model: Audio.sinks
        ListRow {
            required property var modelData
            icon: Icons.speaker
            title: prettyAudioName(modelData.description || modelData.name, false)
            sub: modelData === Audio.sink ? "Default output" : ""
            active: modelData === Audio.sink
            onClicked: Audio.setDefault(modelData, true)
        }
    }

    Rectangle {
        Layout.fillWidth: true
        visible: Audio.hasMic || Audio.sources.length > 0
        height: 1
        color: Theme.border
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: Audio.hasMic || Audio.sources.length > 0
        spacing: Theme.cardSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap

            Text {
                text: Audio.micMuted ? Icons.micOff : Icons.mic
                color: Audio.micMuted ? Theme.danger : Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 24
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.labelSpacing
                SectionHeader {
                    Layout.fillWidth: true
                    text: "INPUT"
                }
                Text {
                    Layout.fillWidth: true
                    text: Audio.micMuted ? "Muted" : Math.round(Audio.micVolume * 100) + "%"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            MiniToggle {
                checked: !Audio.micMuted
                onToggled: Audio.toggleMicMute()
            }
        }

        ValueSlider {
            from: 0
            to: 100
            value: Math.round(Audio.micVolume * 100)
            label: "Input"
            suffix: "%"
            showHeader: false
            onMoved: v => Audio.setMicVolume(v / 100)
        }
    }

    Repeater {
        model: Audio.sources
        ListRow {
            required property var modelData
            icon: Icons.mic
            title: prettyAudioName(modelData.description || modelData.name, true)
            sub: modelData === Audio.source ? "Default input" : ""
            active: modelData === Audio.source
            onClicked: Audio.setDefault(modelData, false)
        }
    }
}
