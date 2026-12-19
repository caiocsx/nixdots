//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import qs.state
import qs.services
import qs.modules.bar
import qs.modules.centerhub
import qs.modules.notifications
import qs.popups

ShellRoot {
    Bar {}
    NotificationPopups {}

    Loader {
        active: PopupState.open || PopupState.closing
        sourceComponent: PopupHost {
            barWindow: PopupState.barWindow
            target: PopupState.target
        }
    }

    Loader {
        active: ShellState.hubOpen || ShellState.hubClosing
        sourceComponent: CenterHub {
            barWindow: ShellState.hubWindow
            target: ShellState.hubTarget
            open: ShellState.hubOpen
            onDismissed: ShellState.dismissHub()
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            ShellState.shown = !ShellState.shown;
        }
        function show(): void {
            ShellState.shown = true;
        }
        function hide(): void {
            ShellState.shown = false;
        }
    }

    IpcHandler {
        target: "notifications"

        function toggle(): void {
            if (ShellState.hubWindow && ShellState.hubTarget)
                ShellState.toggleHub(ShellState.hubWindow, ShellState.hubTarget, "notifications");
            else
                Notifications.toggleCenter();
        }
        function open(): void {
            if (ShellState.hubWindow && ShellState.hubTarget)
                ShellState.openHubTab("notifications", ShellState.hubWindow, ShellState.hubTarget);
        }
        function close(): void {
            if (ShellState.hubOpen && ShellState.hubTab === "notifications")
                ShellState.dismissHub();
        }
        function dnd(): void {
            Notifications.toggleDnd();
        }
        function clear(): void {
            Notifications.clearAll();
        }
    }
}
