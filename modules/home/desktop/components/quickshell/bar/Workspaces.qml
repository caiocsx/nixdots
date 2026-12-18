// Hyprland workspaces as dots (active workspace becomes a dash).
// Left-click = switch, right-click = hyprexpo overview, wheel = prev/next.

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config

Item {
    id: root

    required property var monitor
    property int persistent: 5

    readonly property var hyprMonitor: Hyprland.monitorFor(monitor)
    readonly property int activeId: hyprMonitor?.activeWorkspace?.id ?? -1
    readonly property var existing: Hyprland.workspaces.values.filter(w => w.id > 0)

    readonly property var ids: {
        const s = new Set();
        for (let i = 1; i <= persistent; i++) s.add(i);
        for (const w of existing) {
            if (w.monitor?.name === monitor.name) s.add(w.id);
        }
        return Array.from(s).sort((a, b) => a - b);
    }

    implicitWidth: row.implicitWidth + 16
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.ids

            Rectangle {
                id: ws
                required property int modelData
                readonly property bool current: modelData === root.activeId
                readonly property bool occupied: root.existing.some(w => w.id === modelData)

                implicitWidth: current ? 24 : 8
                implicitHeight: 8
                radius: 0
                color: current ? Theme.accent
                    : occupied ? Theme.text
                    : Theme.withAlpha(Theme.muted, 0.35)

                Behavior on implicitWidth { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 120 } }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        if (event.button === Qt.RightButton) {
                            Hyprland.dispatch(
                                Hyprland.usingLua
                                    ? "hl.plugin.hyprexpo.expo('toggle')"
                                    : "hyprexpo:expo toggle"
                            );
                        } else {
                            Hyprland.dispatch(
                                Hyprland.usingLua
                                    ? "hl.dsp.focus({ workspace = " + ws.modelData + " })"
                                    : "workspace " + ws.modelData
                            );
                        }
                    }
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => Hyprland.dispatch(
            Hyprland.usingLua
                ? (event.angleDelta.y > 0
                    ? "hl.dsp.focus({ workspace = 'm-1' })"
                    : "hl.dsp.focus({ workspace = 'm+1' })")
                : (event.angleDelta.y > 0 ? "workspace e-1" : "workspace e+1")
        )
    }
}
