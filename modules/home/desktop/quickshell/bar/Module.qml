// A single bar module, selected by name from the layout ("clock", "workspaces:kanji", ...).

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Item {
    id: root

    required property string spec
    required property var monitor
    required property var window
    required property var layout

    readonly property string kind: spec.split(":")[0]
    readonly property string arg: spec.split(":")[1] ?? ""

    readonly property var comps: ({
        workspaces: workspacesC,
        window: windowC,
        clock: clockC,
        date: dateC,
        datetime: datetimeC,
        launcher: launcherC,
        power: powerC,
        network: networkC,
        bluetooth: bluetoothC,
        volume: volumeC,
        brightness: brightnessC,
        battery: batteryC,
        cpu: cpuC,
        memory: memoryC,
        profile: profileC,
        notification: notificationC,
        tray: trayC,
        clipboard: clipboardC
    })

    visible: ({
        bluetooth: Bluetooth.available,
        brightness: Config.brightnessAvailable && Brightness.available,
        battery: Config.batteryAvailable && Battery.available,
        profile: PowerProfile.available
    })[kind] ?? true

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    Item {
        id: frame
        anchors.fill: parent
        implicitWidth: loader.implicitWidth
        implicitHeight: root.layout.height - 6

        Loader {
            id: loader
            anchors.centerIn: parent
            sourceComponent: root.comps[root.kind] ?? unknownC
        }
    }

    // ── Components ───────────────────────────────────────────────────

    Component {
        id: workspacesC
        Workspaces {
            monitor: root.monitor
        }
    }

    Component {
        id: windowC
        Text {
            id: windowLabel
            width: Math.min(implicitWidth, 320)
            text: {
                const t = ToplevelManager.activeToplevel;
                if (!t) return "";
                if (root.arg !== "app") return t.title;
                const id = (t.appId || "").split(".").pop();
                return id.charAt(0).toUpperCase() + id.slice(1);
            }
            color: Theme.subtext
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 2
            elide: Text.ElideRight

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: BarPopup.toggle("window", windowLabel, root.window)
            }
        }
    }

    Component {
        id: clockC
        ClockItem {
            barWindow: root.window
            format: "HH:mm:ss"
            altFormat: "HH:mm - MMMM dd, yyyy"
            labelColor: Theme.text
        }
    }

    Component {
        id: dateC
        ClockItem {
            barWindow: root.window
            format: "ddd dd MMM"
            allowAlternate: false
        }
    }

    Component {
        id: datetimeC
        ClockItem {
            barWindow: root.window
            format: "ddd dd MMM   HH:mm"
            allowAlternate: false
            labelColor: Theme.text
        }
    }

    Component {
        id: launcherC
        BarItem {
            icon: Icons.nixos
            onClicked: Quickshell.execDetached(["vicinae", "vicinae://toggle"])
            onRightClicked: Quickshell.execDetached(["vicinae", "vicinae://launch/power"])
        }
    }

    Component {
        id: powerC
        BarItem {
            icon: String.fromCodePoint(0xF0425)
            iconColor: Theme.danger
            onClicked: Quickshell.execDetached(["vicinae", "vicinae://launch/power"])
        }
    }

    Component {
        id: networkC
        BarItem {
            id: networkItem
            icon: Network.ethConnected
                ? Icons.ethernet
                : Network.ssid !== ""
                    ? Icons.wifiStrength[Math.min(4, Math.floor(Network.wifiSignal / 20))]
                    : (!Network.hasWifi && Network.ethDevice !== "" ? Icons.ethernet : Icons.wifiOff)
            dimmed: !Network.online
            onClicked: BarPopup.toggle("network", networkItem, root.window)
            onMiddleClicked: if (Network.hasWifi) Network.toggle()
        }
    }

    Component {
        id: bluetoothC
        BarItem {
            id: bluetoothItem
            icon: !Bluetooth.powered
                ? Icons.bluetoothOff
                : Bluetooth.device !== "" ? Icons.bluetoothOn : Icons.bluetooth
            dimmed: !Bluetooth.powered
            onClicked: BarPopup.toggle("bluetooth", bluetoothItem, root.window)
            onMiddleClicked: Bluetooth.toggle()
        }
    }

    Component {
        id: volumeC
        BarItem {
            id: volumeItem
            icon: Icons.volumeForLevel(Audio.volume, Audio.muted)
            dimmed: Audio.muted
            onClicked: BarPopup.toggle("volume", volumeItem, root.window)
            onRightClicked: Audio.toggleMute()
            onMiddleClicked: if (Audio.hasMic) Audio.toggleMicMute()
            onScrolled: d => Audio.setVolume(Audio.volume + (d > 0 ? 0.05 : -0.05))
        }
    }

    Component {
        id: brightnessC
        BarItem {
            id: brightnessItem
            visible: Config.brightnessAvailable && Brightness.available
            icon: Icons.brightness
            label: Math.round(Brightness.value * 100) + "%"
            onClicked: BarPopup.toggle("brightness", brightnessItem, root.window)
            onScrolled: d => Brightness.setValue(Brightness.value + (d > 0 ? 0.05 : -0.05))
        }
    }

    Component {
        id: batteryC
        BarItem {
            id: batteryItem
            visible: Config.batteryAvailable && Battery.available
            icon: Battery.percent <= 10 && !Battery.charging
                ? Icons.batteryAlert
                : Icons.batteryForLevel(Battery.percent, Battery.charging)
            label: Battery.percent + "%"
            iconColor: Battery.charging && Battery.percent <= 20 ? Theme.green
                : Battery.percent <= 10 && !Battery.charging ? Theme.danger
                : Battery.percent <= 20 && !Battery.charging ? Theme.warning
                : Theme.text
            onClicked: BarPopup.toggle("battery", batteryItem, root.window)
        }
    }

    Component {
        id: cpuC
        BarItem {
            id: cpuItem
            icon: Icons.cpu
            label: Math.round(SystemStats.cpu * 100) + "%"
            iconColor: SystemStats.cpu > 0.8 ? Theme.rose : Theme.text
            onClicked: BarPopup.toggle("memory", cpuItem, root.window)
            onRightClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
        }
    }

    Component {
        id: memoryC
        BarItem {
            id: memoryItem
            icon: Icons.memory
            label: Math.round(SystemStats.mem * 100) + "%"
            onClicked: BarPopup.toggle("memory", memoryItem, root.window)
            onRightClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
        }
    }

    Component {
        id: profileC
        BarItem {
            id: profileItem
            visible: PowerProfile.available
            icon: PowerProfile.current === "performance" ? Icons.speed
                : PowerProfile.current === "power-saver" ? Icons.leaf : Icons.balance
            onClicked: BarPopup.toggle("profile", profileItem, root.window)
        }
    }

    Component {
        id: notificationC
        BarItem {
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
            onClicked: Notifications.toggleCenter()
            onRightClicked: Notifications.toggleDnd()
            onMiddleClicked: Notifications.clearAll()
        }
    }

    Component {
        id: clipboardC
        BarItem {
            icon: Icons.clipboard
            onClicked: Quickshell.execDetached(["vicinae", "vicinae://launch/clipboard/history"])
        }
    }

    Component {
        id: trayC
        Loader {
            sourceComponent: root.arg === "popup" ? trayPopupC : trayInlineC
        }
    }

    Component {
        id: trayInlineC
        Item {
            visible: tray.implicitWidth > 0
            implicitWidth: tray.implicitWidth + 12
            implicitHeight: tray.implicitHeight

            Tray {
                id: tray
                anchors.centerIn: parent
                window: root.window
            }
        }
    }

    Component {
        id: trayPopupC
        BarItem {
            id: trayBtn
            icon: Icons.tray
            onClicked: BarPopup.toggle("tray", trayBtn, root.window)
        }
    }

    Component {
        id: unknownC
        BarText { text: "?" + root.spec; color: Theme.danger }
    }
}
