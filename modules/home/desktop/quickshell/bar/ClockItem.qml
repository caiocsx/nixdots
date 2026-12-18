// Clock in the bar: left-click opens the calendar, right-click toggles format.

import QtQuick
import qs.config

BarItem {
    id: root

    required property var barWindow
    property string format: "HH:mm:ss"
    property string altFormat: "HH:mm - MMMM dd, yyyy"
    property bool allowAlternate: true
    property bool alternate: false

    tabular: true
    label: Qt.formatDateTime(BarState.clock.date, alternate ? altFormat : format)

    function openCal()  { calendar.open = true; }
    function closeCal() { calendar.open = false; }
    function toggleCalendar() {
        if (calendar.open) closeCal();
        else openCal();
    }

    onClicked: toggleCalendar()
    onRightClicked: if (allowAlternate) alternate = !alternate

    CalendarPopup {
        id: calendar
        barWindow: root.barWindow
        target: root
        open: false

        onDismissed: calendar.open = false
    }
}
