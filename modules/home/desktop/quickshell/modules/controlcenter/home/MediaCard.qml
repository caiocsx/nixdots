pragma ComponentBehavior: Bound

import Quickshell.Services.Mpris
import QtQuick
import "../../../utils/Format.js" as Format
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    id: root
    readonly property MprisPlayer activePlayer: Media.activePlayer
    readonly property bool playerMenuOpen: selector.expanded
    readonly property real duration: activePlayer?.lengthSupported ? Math.max(0, activePlayer.length) : 0
    readonly property bool hasProgress: duration > 0 && !!activePlayer?.positionSupported
    readonly property real elapsed: {
        // MPRIS updates position on seeks, not on every second of playback.
        const tick = progressClock.tick;
        return hasProgress ? Math.min(duration, Math.max(0, activePlayer.position)) : 0;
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
                IconText {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF075A)
                    color: Theme.muted
                    font.pixelSize: 34
                    visible: albumArt.status !== Image.Ready
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: false
                Layout.preferredHeight: 124
                spacing: Theme.rowSpacing
                Item {
                    Layout.fillHeight: true
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.rightMargin: selector.expanded ? selector.width + Theme.gap : 0
                    spacing: Theme.rowSpacing
                    StyledText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        textFormat: Text.PlainText
                        text: root.activePlayer ? (root.activePlayer.trackTitle || "Unknown title") : "Nothing playing"
                        font.pixelSize: 15
                        font.bold: true
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        textFormat: Text.PlainText
                        text: root.activePlayer ? (root.activePlayer.trackArtist || root.activePlayer.identity) : "Start a player to see track details"
                        color: Theme.subtext
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }
                Item {
                    Layout.fillHeight: true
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
                            IconText {
                                anchors.centerIn: parent
                                text: modelData === "prev" ? "󰒮" : modelData === "next" ? "󰒭" : root.activePlayer?.isPlaying ? "Ⅱ" : "▶"
                                color: modelData === "toggle" ? Theme.accent : Theme.text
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
                    Item {
                        Layout.fillWidth: true
                    }
                    PlayerSelector {
                        id: selector
                        Layout.preferredWidth: implicitWidth
                        Layout.minimumWidth: 0
                        players: Media.players
                        activePlayer: root.activePlayer
                        onPlayerSelected: player => Media.selectedPlayer = player.dbusName
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.hasProgress
            spacing: Theme.gap
            StyledText {
                text: Format.timeLabel(root.elapsed)
                color: Theme.subtext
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
            StyledText {
                text: Format.timeLabel(root.duration)
                color: Theme.muted
                font.pixelSize: 11
            }
        }
    }
}
