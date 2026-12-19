// Transparent full-width top bar, one per monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.state

Scope {
    id: root

    readonly property var layoutConfig: ShellState.layout
    readonly property var activeModules: [...(layoutConfig.left ?? []), ...(layoutConfig.center ?? []), ...(layoutConfig.right ?? [])]

    function hasModule(name) {
        return activeModules.some(spec => String(spec).split(":")[0] === name);
    }

    Timer {
        interval: 3000
        repeat: true
        running: ShellState.shown
        triggeredOnStart: true
        onTriggered: {
            if (root.hasModule("volume"))
                Audio.refresh();
            if (root.hasModule("network"))
                Network.refresh();
            if (root.hasModule("bluetooth"))
                Bluetooth.refresh();
            if (root.hasModule("battery"))
                Battery.refresh();
            if (root.hasModule("brightness"))
                Brightness.refresh();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData

            screen: modelData
            visible: ShellState.shown
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: root.layoutConfig.height
            color: "transparent"
            WlrLayershell.namespace: "quickshell-bar"

            Section {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                specs: root.layoutConfig.left
                monitor: win.modelData
                window: win
                layout: root.layoutConfig
            }

            Section {
                anchors.centerIn: parent
                specs: root.layoutConfig.center
                monitor: win.modelData
                window: win
                layout: root.layoutConfig
            }

            Section {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                specs: root.layoutConfig.right
                monitor: win.modelData
                window: win
                layout: root.layoutConfig
            }
        }
    }
}
