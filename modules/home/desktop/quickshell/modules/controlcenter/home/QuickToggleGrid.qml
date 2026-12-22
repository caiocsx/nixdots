import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls

GridLayout {
    Layout.fillWidth: true
    columns: 4
    columnSpacing: Theme.cardSpacing
    rowSpacing: Theme.cardSpacing

    QuickToggle {
        icon: Network.desiredState ? Icons.wifi : Icons.wifiOff
        label: "Wi-Fi"
        checked: Network.desiredState
        busy: Network.busy
        enabled: Network.hasWifi
        onToggled: Network.toggle()
    }
    QuickToggle {
        icon: Bluetooth.desiredState ? Icons.bluetooth : Icons.bluetoothOff
        label: "Bluetooth"
        checked: Bluetooth.desiredState
        busy: Bluetooth.busy
        enabled: Bluetooth.available
        onToggled: Bluetooth.toggle()
    }
    QuickToggle {
        icon: Icons.coffee
        label: "Caffeine"
        checked: QuickToggles.caffeine
        onToggled: QuickToggles.toggleCaffeine()
    }
    QuickToggle {
        icon: Icons.brightness
        label: "Night Light"
        checked: QuickToggles.nightLight
        busy: QuickToggles.nightLightBusy
        onToggled: QuickToggles.toggleNightLight()
    }
}
