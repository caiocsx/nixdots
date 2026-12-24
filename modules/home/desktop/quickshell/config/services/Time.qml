pragma Singleton

import QtQuick
import Quickshell

Singleton {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date now: clock.date
    readonly property string formattedTime: Qt.formatDateTime(now, "HH:mm")
    readonly property string formattedDate: Qt.formatDateTime(now, "ddd, dd MMM")
}
