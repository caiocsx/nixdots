import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.state
import qs.services
import qs.components.controls
import qs.components.containers

ColumnLayout {
    spacing: Theme.cardSpacing

    ListRow {
        icon: Icons.overview
        title: ToplevelManager.activeToplevel?.title || "No active window"
        sub: ToplevelManager.activeToplevel?.appId || ""
        active: true
        interactive: false
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing
        TextButton {
            text: "Float"
            onClicked: Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.window.float({ action = 'toggle' })" : "togglefloating")
        }
        TextButton {
            text: "Fullscreen"
            onClicked: Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.window.fullscreen()" : "fullscreen")
        }
        TextButton {
            text: Icons.close + " Close"
            primary: true
            onClicked: {
                Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.window.close()" : "closewindow");
                PopupState.close();
            }
        }
    }
}
