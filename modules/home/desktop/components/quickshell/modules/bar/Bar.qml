pragma ComponentBehavior: Bound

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

    Timer {
        interval: 30000
        repeat: true
        running: ShellState.shown && Config.brightnessAvailable && root.activeModules.some(spec => String(spec).split(":")[0] === "brightness")
        onTriggered: Brightness.refresh()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property ShellScreen modelData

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
                monitor: win.screen
            }

            Section {
                anchors.centerIn: parent
                specs: root.layoutConfig.center
                monitor: win.screen
            }

            Section {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                specs: root.layoutConfig.right
                monitor: win.screen
            }
        }
    }
}
