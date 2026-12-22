import Quickshell.Io
import qs.state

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
