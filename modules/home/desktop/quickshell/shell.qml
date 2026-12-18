//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import qs.bar
import qs.services

ShellRoot {
    Bar {}

    Loader {
        active: BarPopup.open || BarPopup.closing
        sourceComponent: ModulePopup {
            barWindow: BarPopup.barWindow
            target: BarPopup.target
        }
    }

    Loader {
        active: BarState.calendarOpen || BarState.calendarClosing
        sourceComponent: CalendarPopup {
            barWindow: BarState.calendarWindow
            target: BarState.calendarTarget
            open: BarState.calendarOpen
            onDismissed: BarState.dismissCalendar()
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void { BarState.shown = !BarState.shown; }
        function show(): void { BarState.shown = true; }
        function hide(): void { BarState.shown = false; }
    }
}
