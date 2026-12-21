//@ pragma UseQApplication
//@ pragma Env QT_IM_MODULE=compose

import QtQuick
import Quickshell
import Quickshell.Io
import qs.state
import qs.services
import qs.modules.bar
import qs.modules.controlcenter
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
        active: ShellState.controlCenterOpen || ShellState.controlCenterClosing
        sourceComponent: ControlCenter {
            barWindow: ShellState.controlCenterWindow
            target: ShellState.controlCenterTarget
            open: ShellState.controlCenterOpen
            onDismissed: ShellState.dismissControlCenter()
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
            if (ShellState.controlCenterWindow && ShellState.controlCenterTarget)
                ShellState.toggleControlCenter(ShellState.controlCenterWindow, ShellState.controlCenterTarget, "notifications");
        }
        function open(): void {
            if (ShellState.controlCenterWindow && ShellState.controlCenterTarget)
                ShellState.openControlCenterTab("notifications", ShellState.controlCenterWindow, ShellState.controlCenterTarget);
        }
        function close(): void {
            if (ShellState.controlCenterOpen && ShellState.controlCenterTab === "notifications")
                ShellState.dismissControlCenter();
        }
        function dnd(): void {
            Notifications.toggleDnd();
        }
        function clear(): void {
            Notifications.clearAll();
        }
    }
}
