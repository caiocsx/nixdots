//@ pragma UseQApplication
//@ pragma Env QT_IM_MODULE=compose

import QtQuick
import Quickshell
import qs.ipc
import qs.state
import qs.services
import qs.modules.controlcenter
import qs.modules.popups
import qs.modules.bar
import qs.modules.notifications

ShellRoot {
    Bar {}
    NotificationPopups {}
    BarIpc {}
    ControlCenterIpc {}
    NotificationsIpc {}

    Loader {
        active: PopupState.open || PopupState.closing
        sourceComponent: PopupHost {
            target: PopupState.target
            barWindow: target.QsWindow.window
        }
    }

    Loader {
        active: ShellState.controlCenterOpen || ShellState.controlCenterClosing
        sourceComponent: ControlCenter {
            target: ShellState.controlCenterTarget
            barWindow: target.QsWindow.window
            open: ShellState.controlCenterOpen
            onDismissed: ShellState.dismissControlCenter()
        }
    }

    Binding {
        target: Network
        property: "monitoring"
        value: PopupState.open && PopupState.kind === "network"
    }
    Binding {
        target: Bluetooth
        property: "monitoring"
        value: PopupState.open && PopupState.kind === "bluetooth"
    }
    Binding {
        target: Notifications
        property: "centerOpen"
        value: ShellState.controlCenterOpen && ShellState.controlCenterTab === "notifications"
    }
}
