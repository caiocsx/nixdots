import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.config
import qs.state
import qs.services
import qs.components

ColumnLayout {
    id: root
    readonly property var players: Mpris.players.values
    property string selectedPlayer: ""
    readonly property var activePlayer: players.find(p => p.dbusName === selectedPlayer) ?? players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property real duration: activePlayer?.lengthSupported ? Math.max(0, activePlayer.length) : 0
    readonly property bool hasProgress: duration > 0 && !!activePlayer?.positionSupported
    readonly property real elapsed: {
        // MPRIS updates position on seeks, not on every second of playback.
        const tick = progressClock.tick;
        return hasProgress ? Math.min(duration, Math.max(0, activePlayer.position)) : 0;
    }

    function selectPlayer(delta) {
        if (players.length < 2)
            return;
        const index = players.indexOf(activePlayer);
        selectedPlayer = players[(index + delta + players.length) % players.length].dbusName;
    }

    function timeLabel(seconds) {
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.floor(seconds / 60) % 60;
        return (hours ? hours + ":" + String(minutes).padStart(2, "0") : minutes) + ":" + String(Math.floor(seconds % 60)).padStart(2, "0");
    }

    Timer {
        id: progressClock
        property int tick: 0
        interval: 1000
        running: root.visible && root.hasProgress && root.activePlayer.isPlaying
        repeat: true
        triggeredOnStart: true
        onTriggered: tick++
    }

    FileView {
        id: hostFile
        path: "/etc/hostname"
        printErrors: false
    }

    FileView {
        id: osFile
        path: "/etc/os-release"
        printErrors: false
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        watchChanges: true
        printErrors: false
    }

    Timer {
        interval: 60000
        repeat: true
        running: root.visible
        onTriggered: uptimeFile.reload()
    }
    onVisibleChanged: if (visible) {
        if (Config.weatherEnabled && !Weather.available)
            Weather.refresh();
        if (Config.brightnessAvailable)
            Brightness.refresh();
    }

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.sectionSpacing

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing

        ControlCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: Math.max(122, systemInfo.implicitHeight + 2 * Theme.popupPadding)
            ColumnLayout {
                id: systemInfo
                anchors.fill: parent
                anchors.margins: Theme.popupPadding
                spacing: 5
                Text {
                    Layout.fillWidth: true
                    text: (Quickshell.env("USER") || "user") + "@" + hostFile.text().trim()
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: {
                        const match = osFile.text().match(/^PRETTY_NAME="?([^"\n]+)"?/m);
                        return (match ? match[1] : "Linux");
                    }
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: "Hyprland"
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
                Text {
                    text: {
                        const seconds = parseFloat(uptimeFile.text().split(" ")[0] || "0");
                        const hours = Math.floor(seconds / 3600);
                        const days = Math.floor(hours / 24);
                        return "Uptime:  " + (days ? days + "d " : "") + (hours % 24) + "h " + Math.floor(seconds / 60) % 60 + "m";
                    }
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
        }

        ControlCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: Math.max(122, clockInfo.implicitHeight + 2 * Theme.popupPadding)
            ColumnLayout {
                id: clockInfo
                anchors.fill: parent
                anchors.margins: Theme.popupPadding
                spacing: Theme.compactSpacing
                Text {
                    text: Qt.formatDateTime(ShellState.clock.date, "HH:mm:ss")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 26
                    font.bold: true
                }
                Text {
                    Layout.fillWidth: true
                    text: Qt.formatDate(ShellState.clock.date, "dddd, d MMMM yyyy")
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
                Text {
                    text: Config.weatherEnabled && Weather.available ? Weather.icon + " " + Math.round(Weather.temp) + "°C · " + Weather.description : "Weather unavailable"
                    color: Theme.accent
                    font.family: Config.weatherEnabled && Weather.available ? Theme.iconFont : Theme.font
                    font.pixelSize: 12
                }
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 4
        columnSpacing: Theme.cardSpacing
        rowSpacing: Theme.cardSpacing

        QuickToggle {
            icon: Network.desiredState ? Icons.wifi : Icons.wifiOff
            label: "Wi-Fi"
            checked: Network.desiredState
            busy: Network.busy
            enabled: Network.hasWifi
            onToggled: Network.toggle()
        }
        QuickToggle {
            icon: Bluetooth.desiredState ? Icons.bluetooth : Icons.bluetoothOff
            label: "Bluetooth"
            checked: Bluetooth.desiredState
            busy: Bluetooth.busy
            enabled: Bluetooth.available
            onToggled: Bluetooth.toggle()
        }
        QuickToggle {
            icon: Icons.coffee
            label: "Caffeine"
            checked: QuickToggles.caffeine
            onToggled: QuickToggles.toggleCaffeine()
        }
        QuickToggle {
            icon: Icons.brightness
            label: "Night Light"
            checked: QuickToggles.nightLight
            busy: QuickToggles.nightLightBusy
            onToggled: QuickToggles.toggleNightLight()
        }
    }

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

    ControlCard {
        Layout.fillWidth: true
        implicitHeight: 198
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.popupPadding
            spacing: Theme.sectionSpacing

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.popupPadding
                Rectangle {
                    Layout.preferredWidth: 124
                    Layout.preferredHeight: 124
                    color: Theme.surface2
                    clip: true
                    Image {
                        id: albumArt
                        anchors.fill: parent
                        source: root.activePlayer?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        text: String.fromCodePoint(0xF075A)
                        color: Theme.muted
                        font.family: Theme.iconFont
                        font.pixelSize: 34
                        visible: albumArt.status !== Image.Ready
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowSpacing
                    Text {
                        Layout.fillWidth: true
                        text: root.activePlayer ? (root.activePlayer.trackTitle || "Unknown title") : "Nothing playing"
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.bold: true
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.activePlayer ? (root.activePlayer.trackArtist || root.activePlayer.identity) : "Start a player to see track details"
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: Theme.rowSpacing
                        spacing: Theme.compactSpacing
                        Repeater {
                            model: ["prev", "toggle", "next"]
                            Rectangle {
                                required property string modelData
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: Theme.controlHeight
                                color: control.containsMouse ? Theme.surface2 : "transparent"
                                border.width: 1
                                border.color: control.containsMouse ? Theme.accent : Theme.border
                                opacity: control.enabled ? 1 : 0.4
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData === "prev" ? "󰒮" : modelData === "next" ? "󰒭" : root.activePlayer?.isPlaying ? "Ⅱ" : "▶"
                                    color: modelData === "toggle" ? Theme.accent : Theme.text
                                    font.family: Theme.iconFont
                                    font.pixelSize: 15
                                }
                                MouseArea {
                                    id: control
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: !!root.activePlayer && (modelData === "prev" ? root.activePlayer.canGoPrevious : modelData === "next" ? root.activePlayer.canGoNext : root.activePlayer.canTogglePlaying)
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: {
                                        if (modelData === "prev")
                                            root.activePlayer.previous();
                                        else if (modelData === "next")
                                            root.activePlayer.next();
                                        else
                                            root.activePlayer.togglePlaying();
                                    }
                                }
                            }
                        }
                        Item { Layout.fillWidth: true }
                        RowLayout {
                            visible: root.players.length > 1
                            spacing: Theme.rowSpacing
                            TextButton {
                                text: "<"
                                Layout.preferredWidth: Theme.controlHeight
                                onClicked: root.selectPlayer(-1)
                            }
                            Text {
                                Layout.maximumWidth: 112
                                text: root.activePlayer?.identity ?? ""
                                color: Theme.accent
                                font.family: Theme.font
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                            TextButton {
                                text: ">"
                                Layout.preferredWidth: Theme.controlHeight
                                onClicked: root.selectPlayer(1)
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.hasProgress
                spacing: Theme.gap
                Text {
                    text: root.timeLabel(root.elapsed)
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 11
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 3
                    color: Theme.border
                    Rectangle {
                        height: parent.height
                        width: root.hasProgress ? parent.width * root.elapsed / root.duration : 0
                        color: Theme.accent
                    }
                }
                Text {
                    text: root.timeLabel(root.duration)
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
        }
    }
}
