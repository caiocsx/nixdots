import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography

RowLayout {
    Layout.fillWidth: true
    spacing: Theme.cardSpacing

    IconText {
        text: Network.ethConnected ? Icons.ethernet : (Network.enabled ? Icons.wifiStrength[Math.min(4, Math.floor(Network.wifiSignal / 20))] : Icons.wifiOff)
        color: Network.online ? Theme.accent : Theme.muted
        font.pixelSize: 24
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.labelSpacing
        StyledText {
            Layout.fillWidth: true
            text: Network.ethConnected ? "Ethernet" + (Network.ethSpeed ? " (" + Network.ethSpeed + ")" : "") : (Network.ssid !== "" ? Network.ssid : "Not connected")
            font.bold: true
            elide: Text.ElideRight
        }
        StyledText {
            Layout.fillWidth: true
            text: Network.ethConnected ? "Connected" : !Network.enabled ? "Wi-Fi is off" : Network.ssid !== "" ? "Connected" : "Disconnected"
            color: Theme.muted
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    MiniToggle {
        visible: Network.hasWifi
        checked: Network.desiredState
        busy: Network.busy
        onToggled: Network.toggle()
    }
}
