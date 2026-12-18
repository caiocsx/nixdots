pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Bar state: visibility, layout configuration, and shared clock.
Singleton {
    id: root

    property bool shown: Config.barEnabled

    readonly property var layout: ({
        height: 34,
        left: ["workspaces"],
        center: ["notification", "clock"],
        right: ["tray", "volume", "bluetooth", "network", "brightness", "battery"]
    })

    property bool calendarOpen: false
    property bool calendarClosing: false
    property var calendarWindow: null
    property var calendarTarget: null
    property string hubTab: "overview"

    function toggleCalendar(window, target, tab) {
        const nextTab = tab || "overview";
        if (calendarOpen) {
            if (hubTab === nextTab || !tab) {
                calendarOpen = false;
                calendarClosing = true;
                calendarDismissGuard.restart();
                return;
            }
            hubTab = nextTab;
            calendarWindow = window;
            calendarTarget = target;
            return;
        }
        if (calendarClosing) return;
        hubTab = nextTab;
        calendarWindow = window;
        calendarTarget = target;
        calendarOpen = true;
    }

    function dismissCalendar() {
        if (!calendarOpen && !calendarClosing) return;
        calendarOpen = false;
        calendarClosing = true;
        calendarDismissGuard.restart();
    }

    Timer {
        id: calendarDismissGuard
        interval: 200
        onTriggered: root.calendarClosing = false
    }

    property alias clock: sysClock
    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }
}
