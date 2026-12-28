pragma ComponentBehavior: Bound

import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services
import qs.components
import qs.modules.bar.menus.components

ColumnLayout {
    id: root

    readonly property Services.Bluetooth bluetooth: Services.Bluetooth
    readonly property bool powered: bluetooth.enabled && !bluetooth.changing
    readonly property int connectionWidth: Math.ceil(connectionMetrics.advanceWidth)
    readonly property bool agentUnavailable: powered && Services.BluetoothAgent.enabled && !Services.BluetoothAgent.ready

    spacing: Theme.spacing.xl

    Component.onCompleted: root.bluetooth.menuOpen = true
    Component.onDestruction: root.bluetooth.menuOpen = false

    Binding {
        id: discovery

        target: root.bluetooth.adapter
        property: "discovering"
        when: root.powered && !root.bluetooth.blocked
        value: true
        restoreMode: Binding.RestoreBindingOrValue

        Component.onDestruction: discovery.when = false
    }

    Timer {
        id: initialScanTimer

        interval: 10000
        running: root.powered && root.bluetooth.scanning
    }

    TextMetrics {
        id: connectionMetrics

        font.family: Theme.font.family
        font.pixelSize: Theme.font.sm
        text: "Disconnect"
    }

    ControlHeader {
        icon: Icons.bluetoothIcon(root.bluetooth.available, root.bluetooth.enabled, root.bluetooth.connected)
        iconColor: root.powered ? Theme.accent : Theme.muted
        title: {
            if (!root.bluetooth.available)
                return "Bluetooth unavailable";
            return root.bluetooth.current?.name || (root.powered ? "Bluetooth on" : "Bluetooth off");
        }
        status: {
            if (!root.bluetooth.available)
                return "No adapter detected";
            if (root.bluetooth.blocked)
                return "Bluetooth blocked";
            if (root.bluetooth.changing)
                return "Changing power…";
            if (!root.powered)
                return "Bluetooth is off";
            if (root.bluetooth.connected)
                return "Connected";
            const count = root.bluetooth.paired.length;
            return count + (count === 1 ? " paired device" : " paired devices");
        }
        error: root.bluetooth.error || (root.agentUnavailable ? "Pairing agent unavailable." : "")
        toggleVisible: root.bluetooth.available
        checked: root.bluetooth.enabled
        busy: root.bluetooth.busy || root.bluetooth.blocked
        accessibleName: "Bluetooth"

        onToggled: root.bluetooth.toggle()
    }

    Rectangle {
        Layout.fillWidth: true
        visible: root.powered
        implicitHeight: 1
        color: Theme.border
    }

    Section {
        connectionWidth: root.connectionWidth
        visible: root.powered && devices.length > 0
        paired: true
        devices: root.bluetooth.paired
    }

    Section {
        connectionWidth: root.connectionWidth
        visible: root.powered
        scanning: initialScanTimer.running
        paired: false
        devices: root.bluetooth.nearby
    }

    component Section: ColumnLayout {
        id: section

        required property int connectionWidth
        required property bool paired
        required property list<BluetoothDevice> devices

        property bool scanning: false
        property BluetoothDevice expandedDevice

        Layout.fillWidth: true
        spacing: Theme.spacing.md

        onDevicesChanged: {
            if (expandedDevice && !devices.includes(expandedDevice))
                expandedDevice = null;
        }

        StyledText {
            text: section.paired ? "PAIRED DEVICES" : "NEARBY DEVICES"
            font.pixelSize: Theme.font.sm
            font.bold: true
            font.letterSpacing: 1
        }

        StyledText {
            visible: !section.paired && !list.count
            text: section.scanning ? "Looking for devices…" : "No nearby devices"
            color: Theme.muted
            font.pixelSize: Theme.font.sm
        }

        ListView {
            id: list

            readonly property int maxHeight: 184

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, maxHeight)
            visible: count > 0
            activeFocusOnTab: false
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: section.devices

            delegate: DeviceRow {
                required property BluetoothDevice modelData
                required property int index

                width: list.width
                device: modelData
                paired: section.paired
                connectionWidth: section.connectionWidth
                expanded: modelData.paired && section.expandedDevice === modelData

                onExpansionRequested: {
                    list.currentIndex = index;
                    section.expandedDevice = expanded ? null : modelData;
                    Qt.callLater(revealRow);
                }

                function revealRow(): void {
                    if (index >= 0 && list.currentIndex === index) {
                        list.forceLayout();
                        list.positionViewAtIndex(index, ListView.Contain);
                    }
                }

                onActiveFocusChanged: {
                    if (activeFocus)
                        list.currentIndex = index;
                }
            }
        }
    }
}
