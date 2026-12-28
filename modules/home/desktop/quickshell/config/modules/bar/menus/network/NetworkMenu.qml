pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services
import qs.components
import qs.modules.bar.menus.components

ColumnLayout {
    id: root

    property WifiNetwork selected
    readonly property Services.Network network: Services.Network
    readonly property int connectionWidth: Math.ceil(connectionMetrics.advanceWidth)

    spacing: Theme.spacing.xl

    Component.onCompleted: root.network.clearError()
    Component.onDestruction: root.network.clearError()

    function select(network: WifiNetwork): void {
        root.network.clearError();
        selected = selected === network ? null : network;
    }

    Binding {
        id: scanner

        target: root.network.wifiDevice
        property: "scannerEnabled"
        when: root.network.wifiEnabled
        value: true
        restoreMode: Binding.RestoreBindingOrValue

        Component.onDestruction: scanner.when = false
    }

    Timer {
        id: initialScanTimer

        interval: 10000
        running: root.network.wifiEnabled
    }

    Connections {
        target: root.network

        function onWifiEnabledChanged(): void {
            root.selected = null;
        }

        function onNetworksChanged(): void {
            if (root.selected && !root.network.networks.includes(root.selected))
                root.selected = null;
        }

        function onPasswordRequired(network): void {
            root.selected = network;
        }
    }

    Connections {
        target: root.selected

        function onConnectedChanged(): void {
            if (root.selected?.connected)
                root.selected = null;
        }
    }

    TextMetrics {
        id: connectionMetrics

        font.family: Theme.font.family
        font.pixelSize: Theme.font.sm
        text: "Disconnect"
    }

    ControlHeader {
        icon: Icons.networkIcon(root.network.ethernetConnected, root.network.wifiEnabled, root.network.strength)
        iconColor: root.network.connected ? Theme.accent : Theme.muted
        title: {
            if (root.network.ethernetConnected) {
                const speed = root.network.ethernet.linkSpeed;
                return speed ? "Ethernet (" + speed + " Mb/s)" : "Ethernet";
            }
            return root.network.ssid || "Not connected";
        }
        status: {
            if (root.network.connected)
                return "Connected";
            if (!root.network.wifiDevice)
                return "No Wi-Fi adapter";
            return root.network.wifiEnabled ? "Disconnected" : "Wi-Fi is off";
        }
        error: root.network.passwordErrorNetwork ? "" : root.network.error
        toggleVisible: root.network.wifiAvailable
        checked: root.network.wifiEnabled
        busy: root.network.busy
        accessibleName: "Wi-Fi"

        onToggled: root.network.toggleWifi()
    }

    Rectangle {
        Layout.fillWidth: true
        visible: root.network.wifiEnabled
        implicitHeight: 1
        color: Theme.border
    }

    Flickable {
        id: view

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 360)
        visible: root.network.wifiEnabled
        contentWidth: width
        contentHeight: sections.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        function reveal(item: Item): void {
            const y = item.mapToItem(contentItem, 0, 0).y;
            if (y < contentY)
                contentY = y;
            else if (y + item.height > contentY + height)
                contentY = y + item.height - height;
        }

        ColumnLayout {
            id: sections

            width: view.width
            spacing: Theme.spacing.md

            StyledText {
                visible: root.network.known.length > 0
                text: "KNOWN NETWORKS"
                font.bold: true
                font.letterSpacing: 1
                font.pixelSize: Theme.font.sm
            }

            Repeater {
                model: ScriptModel {
                    values: Array.from(root.network.known)
                }

                NetworkDelegate {
                    inKnownSection: true
                }
            }

            StyledText {
                Layout.topMargin: root.network.known.length ? Theme.spacing.xl - sections.spacing : 0
                text: "OTHER NETWORKS"
                font.bold: true
                font.letterSpacing: 1
                font.pixelSize: Theme.font.sm
            }

            StyledText {
                visible: !root.network.otherNetworks.length
                text: initialScanTimer.running ? "Scanning…" : "No other networks found"
                color: Theme.muted
                font.pixelSize: Theme.font.sm
            }

            Repeater {
                model: ScriptModel {
                    values: Array.from(root.network.otherNetworks)
                }

                NetworkDelegate {
                    inKnownSection: false
                }
            }
        }
    }

    component NetworkDelegate: NetworkRow {
        required property WifiNetwork modelData

        network: modelData
        connectionWidth: root.connectionWidth
        selected: root.selected === modelData

        onRequested: root.select(modelData)
        onReveal: view.reveal(this)
    }
}
