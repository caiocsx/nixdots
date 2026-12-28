import qs.core
import qs.services as Services
import qs.components

IconButton {
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    iconSize: Theme.font.lg - 1

    icon: Icons.networkIcon(Services.Network.ethernetConnected, Services.Network.wifiEnabled, Services.Network.strength)

    iconColor: Services.Network.connected ? Theme.foreground : Theme.muted

    onRightClicked: Services.Network.toggleWifi()
}
