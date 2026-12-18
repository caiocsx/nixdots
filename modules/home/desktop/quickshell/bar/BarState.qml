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
        center: ["clock"],
        right: ["tray", "network", "bluetooth", "volume", "brightness", "battery", "notification"]
    })

    property alias clock: sysClock
    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }
}
