import Quickshell.Io
import qs.state

IpcHandler {
    target: "controlCenter"

    function toggle(): void {
        if (ShellState.clockTarget)
            ShellState.toggleControlCenter(ShellState.clockTarget, "");
    }
    function open(tab: string): void {
        if (ShellState.clockTarget && ["home", "calendar", "weather", "system", "notifications"].includes(tab))
            ShellState.openControlCenterTab(tab, ShellState.clockTarget);
    }
    function close(): void {
        ShellState.dismissControlCenter();
    }
}
