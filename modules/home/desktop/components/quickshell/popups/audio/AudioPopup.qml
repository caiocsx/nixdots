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

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: Icons.volumeForLevel(Audio.volume, Audio.muted)
                color: Audio.muted ? Theme.danger : Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 24
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: "OUTPUT"
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                    elide: Text.ElideRight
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
            title: prettyAudioName(modelData.name, false)
            sub: modelData.isDefault ? "Default output" : ""
            active: modelData.isDefault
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
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: Audio.micMuted ? Icons.micOff : Icons.mic
                color: Audio.micMuted ? Theme.danger : Theme.accent
                font.family: Theme.iconFont
                font.pixelSize: 24
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: "INPUT"
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                    elide: Text.ElideRight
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
            title: prettyAudioName(modelData.name, true)
            sub: modelData.isDefault ? "Default input" : ""
            active: modelData.isDefault
            onClicked: Audio.setDefault(modelData, false)
        }
    }
}
