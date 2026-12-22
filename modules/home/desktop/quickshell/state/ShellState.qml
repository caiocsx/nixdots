pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Global shell state: bar visibility, layout, and Control Center state.
Singleton {
    id: root

    property bool shown: Config.barEnabled

    readonly property var layout: ({
            height: 34,
            left: ["workspaces"],
            center: ["notification", "clock"],
            right: ["tray", "volume", "bluetooth", "network", "brightness", "battery"]
        })

    property Item clockTarget: null
    property bool controlCenterOpen: false
    property bool controlCenterClosing: false
    property Item controlCenterTarget: null
    property string controlCenterTab: "home"

    function openControlCenterTab(tab, target) {
        const nextTab = tab || "home";
        if (target)
            controlCenterTarget = target;
        controlCenterTab = nextTab;
        controlCenterOpen = true;
        controlCenterClosing = false;
        controlCenterDismissGuard.stop();
    }

    function toggleControlCenter(target, tab) {
        const nextTab = tab || "home";
        if (controlCenterOpen) {
            if (controlCenterTab === nextTab || !tab) {
                dismissControlCenter();
                return;
            }
            openControlCenterTab(nextTab, target);
            return;
        }
        if (controlCenterClosing)
            return;
        openControlCenterTab(nextTab, target);
    }

    function dismissControlCenter() {
        if (!controlCenterOpen && !controlCenterClosing)
            return;
        controlCenterOpen = false;
        controlCenterClosing = true;
        controlCenterDismissGuard.restart();
    }

    Timer {
        id: controlCenterDismissGuard
        interval: 200
        onTriggered: root.controlCenterClosing = false
    }

    property alias clock: sysClock
    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }
}
