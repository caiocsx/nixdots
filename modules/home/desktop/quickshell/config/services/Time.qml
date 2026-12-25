pragma Singleton

import Quickshell
import QtQml

Singleton {
    readonly property date now: clock.date
    readonly property string formattedTime: Qt.formatDateTime(now, "HH:mm")
    readonly property string formattedDate: Qt.formatDateTime(now, "ddd, dd MMM")

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
