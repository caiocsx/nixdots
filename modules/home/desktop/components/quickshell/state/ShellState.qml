pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Global shell state: bar visibility, layout, and center hub state.
Singleton {
    id: root

    property bool shown: Config.barEnabled

    readonly property var layout: ({
            height: 34,
            left: ["workspaces"],
            center: ["notification", "clock"],
            right: ["tray", "volume", "bluetooth", "network", "brightness", "battery"]
        })

    property bool hubOpen: false
    property bool hubClosing: false
    property var hubWindow: null
    property var hubTarget: null
    property string hubTab: "overview"

    function openHubTab(tab, window, target) {
        const nextTab = tab || "overview";
        if (window)
            hubWindow = window;
        if (target)
            hubTarget = target;
        hubTab = nextTab;
        hubOpen = true;
        hubClosing = false;
        hubDismissGuard.stop();
    }

    function toggleHub(window, target, tab) {
        const nextTab = tab || "overview";
        if (hubOpen) {
            if (hubTab === nextTab || !tab) {
                dismissHub();
                return;
            }
            openHubTab(nextTab, window, target);
            return;
        }
        if (hubClosing)
            return;
        openHubTab(nextTab, window, target);
    }

    function dismissHub() {
        if (!hubOpen && !hubClosing)
            return;
        hubOpen = false;
        hubClosing = true;
        hubDismissGuard.restart();
    }

    Timer {
        id: hubDismissGuard
        interval: 200
        onTriggered: root.hubClosing = false
    }

    property alias clock: sysClock
    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }
}
