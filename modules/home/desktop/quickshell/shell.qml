//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import qs.state
import qs.modules.bar
import qs.modules.centerhub
import qs.popups

ShellRoot {
    Bar {}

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
}
