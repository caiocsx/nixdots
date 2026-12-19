// A single bar module, selected by name from the layout spec.

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs.config
import qs.state
import qs.services

Item {
    id: root

    required property string spec
    required property var monitor
    required property var window
    required property var layout

    readonly property string kind: spec.split(":")[0]
    readonly property string arg: spec.split(":")[1] ?? ""

    readonly property var components: ({
            workspaces: workspacesComponent,
            window: windowComponent,
            clock: clockComponent,
            date: dateComponent,
            datetime: dateTimeComponent,
            launcher: launcherComponent,
            power: powerComponent,
            network: networkComponent,
            bluetooth: bluetoothComponent,
            volume: volumeComponent,
            brightness: brightnessComponent,
            battery: batteryComponent,
            notification: notificationComponent,
            tray: trayComponent,
            clipboard: clipboardComponent
        })

    visible: ({
            bluetooth: Bluetooth.available,
            brightness: Config.brightnessAvailable && Brightness.available,
            battery: Config.batteryAvailable && Battery.available
        })[kind] ?? true

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    Item {
        id: frame
        anchors.fill: parent
        implicitWidth: loader.implicitWidth
        implicitHeight: loader.implicitHeight

        Loader {
            id: loader
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: root.components[root.kind] ?? fallbackComponent
        }
    }

    Component {
        id: workspacesComponent
        Workspaces {
            monitor: root.monitor
        }
    }

    Component {
        id: windowComponent
        BarItem {
            id: windowLabel
            property var activeToplevel: ToplevelManager.activeToplevel
            property bool isActive: activeToplevel?.activated ?? false
            readonly property string title: (isActive && activeToplevel?.title) ? String(activeToplevel.title) : ""

            visible: title !== ""
            icon: Icons.overview
            label: title
            onClicked: PopupState.toggle("window", windowLabel, root.window)
        }
    }

    Component {
        id: clockComponent
        ClockItem {
            barWindow: root.window
            allowAlternate: false
        }
    }

    Component {
        id: dateComponent
        ClockItem {
            barWindow: root.window
            format: "ddd dd MMM"
            allowAlternate: false
        }
    }

    Component {
        id: dateTimeComponent
        ClockItem {
            barWindow: root.window
            format: "ddd dd MMM  HH:mm"
            allowAlternate: false
        }
    }

    Component {
        id: launcherComponent
        BarItem {
            icon: Icons.search
            onClicked: Quickshell.execDetached(["vicinae", "toggle"])
        }
    }

    Component {
        id: powerComponent
        BarItem {
            icon: Icons.power
            iconColor: Theme.danger
            onClicked: Quickshell.execDetached(["vicinae", "vicinae://launch/power"])
        }
    }

    Component {
        id: networkComponent
        BarItem {
            id: networkItem
            icon: Network.ethConnected ? Icons.ethernet : Network.ssid !== "" ? Icons.wifiStrength[Math.min(4, Math.floor(Network.wifiSignal / 20))] : (!Network.hasWifi && Network.ethDevice !== "" ? Icons.ethernet : Icons.wifiOff)
            dimmed: !Network.online
            onClicked: PopupState.toggle("network", networkItem, root.window)
            onMiddleClicked: if (Network.hasWifi)
                Network.toggle()
        }
    }

    Component {
        id: bluetoothComponent
        BarItem {
            id: bluetoothItem
            icon: !Bluetooth.powered ? Icons.bluetoothOff : Bluetooth.device !== "" ? Icons.bluetoothOn : Icons.bluetooth
            dimmed: !Bluetooth.powered
            onClicked: PopupState.toggle("bluetooth", bluetoothItem, root.window)
            onMiddleClicked: Bluetooth.toggle()
        }
    }

    Component {
        id: volumeComponent
        BarItem {
            id: volumeItem
            icon: Icons.volumeForLevel(Audio.volume, Audio.muted)
            onClicked: PopupState.toggle("volume", volumeItem, root.window)
            onMiddleClicked: Audio.toggleMute()
        }
    }

    Component {
        id: brightnessComponent
        BarItem {
            id: brightnessItem
            visible: Config.brightnessAvailable && Brightness.available
            icon: Icons.brightness
            onClicked: PopupState.toggle("brightness", brightnessItem, root.window)
        }
    }

    Component {
        id: batteryComponent
        BarItem {
            id: batteryItem
            visible: Config.batteryAvailable && Battery.available
            icon: Battery.percent <= 10 && !Battery.charging ? Icons.batteryAlert : Icons.batteryForLevel(Battery.percent, Battery.charging)
            label: Battery.percent + "%"
            iconColor: Battery.charging && Battery.percent <= 20 ? Theme.green : Battery.percent <= 10 && !Battery.charging ? Theme.danger : Battery.percent <= 20 && !Battery.charging ? Theme.warning : Theme.text
            onClicked: PopupState.toggle("battery", batteryItem, root.window)
        }
    }

    Component {
        id: notificationComponent
        BarItem {
            id: notificationItem
            icon: ({
                    "notification": Icons.bellBadge,
                    "none": Icons.bellOutline,
                    "dnd-notification": Icons.bellSleep,
                    "dnd-none": Icons.bellOff,
                    "inhibited-notification": Icons.bellOff,
                    "inhibited-none": Icons.bellOff,
                    "dnd-inhibited-notification": Icons.bellOff,
                    "dnd-inhibited-none": Icons.bellOff
                })[Notifications.alt] ?? Icons.bellOutline
            label: Notifications.count > 0 ? String(Notifications.count) : ""
            iconColor: Notifications.count > 0 && !Notifications.dnd ? Theme.accent : Theme.text
            dimmed: Notifications.dnd
            onClicked: ShellState.toggleHub(root.window, notificationItem, "notifications")
            onRightClicked: Notifications.toggleDnd()
            onMiddleClicked: Notifications.clearAll()

            Component.onCompleted: {
                if (!ShellState.hubWindow)
                    ShellState.hubWindow = root.window;
                if (!ShellState.hubTarget)
                    ShellState.hubTarget = notificationItem;
            }
        }
    }

    Component {
        id: clipboardComponent
        BarItem {
            icon: Icons.clipboard
            onClicked: Quickshell.execDetached(["vicinae", "vicinae://launch/clipboard/history"])
        }
    }

    Component {
        id: trayComponent
        BarItem {
            id: trayItem
            readonly property bool hasItems: SystemTray.items.values.length > 0
            visible: hasItems
            icon: (PopupState.open && PopupState.kind === "tray") ? "" : ""
            onClicked: PopupState.toggle("tray", trayItem, root.window)
        }
    }

    Component {
        id: fallbackComponent
        Text {
            text: "?" + root.spec
            color: Theme.danger
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 1
            leftPadding: 6
            rightPadding: 6
        }
    }
}
