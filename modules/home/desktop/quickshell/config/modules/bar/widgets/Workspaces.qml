import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.core

Item {
    id: root

    required property ShellScreen monitor
    property int persistent: 5

    readonly property HyprlandMonitor hyprlandMonitor: Hyprland.monitorFor(monitor)
    readonly property int activeWorkspaceId: hyprlandMonitor?.activeWorkspace?.id ?? -1
    readonly property var existingWorkspaces: Hyprland.workspaces.values.filter(workspace => workspace.id > 0)

    readonly property var workspaceIds: {
        const ids = new Set();
        for (let id = 1; id <= persistent; id++)
            ids.add(id);
        for (const workspace of existingWorkspaces) {
            if (workspace.monitor?.name === monitor.name)
                ids.add(workspace.id);
        }
        return Array.from(ids).sort((a, b) => a - b);
    }

    implicitWidth: workspaceRow.implicitWidth + 16
    implicitHeight: workspaceRow.implicitHeight

    RowLayout {
        id: workspaceRow
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.workspaceIds

            Rectangle {
                id: indicator
                required property int modelData

                readonly property bool current: modelData === root.activeWorkspaceId
                readonly property bool occupied: root.existingWorkspaces.some(
                    workspace => workspace.id === modelData && workspace.monitor?.name === root.monitor.name
                )

                implicitWidth: current ? 24 : 8
                implicitHeight: 8
                radius: Theme.radius
                color: current
                    ? Theme.accent
                    : occupied
                        ? Theme.foreground
                        : Qt.rgba(Theme.muted.r, Theme.muted.g, Theme.muted.b, 0.35)

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: 120 }
                }

                MouseArea {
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
                                    ? "hl.dsp.focus({ workspace = " + indicator.modelData + " })"
                                    : "workspace " + indicator.modelData
                            );
                        }
                    }
                }
            }
        }
    }
}
