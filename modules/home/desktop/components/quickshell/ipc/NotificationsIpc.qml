import Quickshell.Io
import qs.state
import qs.services

IpcHandler {
    target: "notifications"

    function toggle(): void {
        if (ShellState.clockTarget)
            ShellState.toggleControlCenter(ShellState.clockTarget, "notifications");
    }
    function open(): void {
        if (ShellState.clockTarget)
            ShellState.openControlCenterTab("notifications", ShellState.clockTarget);
    }
    function close(): void {
        if (ShellState.controlCenterTab === "notifications")
            ShellState.dismissControlCenter();
    }
    function dnd(): void {
        Notifications.toggleDnd();
    }
    function clear(): void {
        Notifications.clearAll();
    }
}
