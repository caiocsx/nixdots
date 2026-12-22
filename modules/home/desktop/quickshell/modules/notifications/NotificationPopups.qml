import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.state
import qs.components.containers

PanelWindow {
    id: root

    readonly property int barOffset: ShellState.shown ? Theme.barHeight + Theme.popupGap : 0
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: Notifications.popups.count > 0 && !Notifications.centerOpen && !ShellState.controlCenterOpen

    anchors {
        top: true
        right: true
    }
    margins {
        top: root.barOffset + Theme.popupGap
        right: Theme.popupGap
    }

    implicitWidth: Config.notifWidth
    implicitHeight: Math.min(screen?.height ?? 900, list.contentHeight + 4)
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"

    mask: Region {
        item: list.contentItem
    }

    ListView {
        id: list
        anchors.fill: parent
        spacing: 8
        interactive: false
        model: Notifications.popups

        delegate: NotifCard {
            required property int nid
            width: list.width
            notif: Notifications.find(nid)
            onExpired: {
                if (notif && notif.transient)
                    Notifications.dismiss(notif);
                else
                    Notifications.hidePopup(nid);
            }
        }

        add: Transition {
            NumberAnimation {
                property: "x"
                from: Config.notifWidth
                to: 0
                duration: Theme.animSlide
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.animNormal
            }
        }
        remove: Transition {
            NumberAnimation {
                property: "x"
                to: Config.notifWidth
                duration: Theme.animSlow
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                property: "opacity"
                to: 0
                duration: Theme.animNormal
            }
        }
        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: Theme.animSlide
                easing.type: Easing.OutCubic
            }
        }
    }
}
