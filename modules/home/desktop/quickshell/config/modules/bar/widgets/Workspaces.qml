pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components

Item {
    id: root

    required property ShellScreen monitor
    property int persistent: 5

    readonly property HyprlandMonitor hyprlandMonitor: Hyprland.monitorFor(monitor)
    readonly property int activeWorkspaceId: hyprlandMonitor?.activeWorkspace?.id ?? -1
    readonly property list<int> occupiedIds: Hyprland.workspaces.values.filter(workspace => workspace.id > 0 && workspace.monitor?.name === root.monitor.name).map(workspace => workspace.id)

    readonly property list<int> workspaceIds: {
        const ids = new Set();
        for (let id = 1; id <= persistent; id++)
            ids.add(id);
        for (const id of occupiedIds)
            ids.add(id);
        return Array.from(ids).sort((a, b) => a - b);
    }

    implicitWidth: workspaceRow.implicitWidth
    implicitHeight: workspaceRow.implicitHeight

    RowLayout {
        id: workspaceRow

        anchors.centerIn: parent
        spacing: Theme.spacing.lg

        Repeater {
            model: root.workspaceIds

            ButtonBase {
                id: indicator

                required property int modelData

                readonly property bool current: modelData === root.activeWorkspaceId
                readonly property bool occupied: root.occupiedIds.includes(indicator.modelData)

                implicitWidth: current ? 24 : 8
                implicitHeight: 8
                color: current ? Theme.accent : occupied ? Theme.foreground : Theme.withAlpha(Theme.muted, 0.3)

                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onClicked: Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.focus({ workspace = " + indicator.modelData + " })" : "workspace " + indicator.modelData)
                onRightClicked: Hyprland.dispatch(Hyprland.usingLua ? "hl.plugin.hyprexpo.expo('toggle')" : "hyprexpo:expo toggle")

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: Theme.animation.normal
                        easing.type: Theme.animation.easing
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animation.fast
                    }
                }
            }
        }
    }
}
