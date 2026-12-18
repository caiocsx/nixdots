// Transparent full-width top bar, one per monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Scope {
    id: root

    readonly property var lay: BarState.layout
    readonly property var activeModules: [
        ...(lay.left ?? []),
        ...(lay.center ?? []),
        ...(lay.right ?? [])
    ]

    function hasModule(name) {
        return activeModules.some(spec => String(spec).split(":")[0] === name);
    }

    Timer {
        interval: 3000
        repeat: true
        running: BarState.shown
        triggeredOnStart: true
        onTriggered: {
            if (root.hasModule("volume")) Audio.refresh();
            if (root.hasModule("network")) Network.refresh();
            if (root.hasModule("bluetooth")) Bluetooth.refresh();
            if (root.hasModule("battery")) Battery.refresh();
            if (root.hasModule("brightness")) Brightness.refresh();
            if (root.hasModule("profile")) PowerProfile.refresh();
            if (root.hasModule("memory") || root.hasModule("cpu")) SystemStats.refresh();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData

            screen: modelData
            visible: BarState.shown
            anchors { top: true; left: true; right: true }
            implicitHeight: root.lay.height
            color: "transparent"
            WlrLayershell.namespace: "quickshell-bar"

            Section {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                specs: root.lay.left
                monitor: win.modelData
                window: win
                layout: root.lay
            }

            Section {
                anchors.centerIn: parent
                specs: root.lay.center
                monitor: win.modelData
                window: win
                layout: root.lay
            }

            Section {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                specs: root.lay.right
                monitor: win.modelData
                window: win
                layout: root.lay
            }
        }
    }
}
