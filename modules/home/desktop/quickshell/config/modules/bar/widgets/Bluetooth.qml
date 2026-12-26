import qs.core
import qs.services as Services
import qs.components

IconButton {
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    icon: Icons.bluetoothIcon(Services.Bluetooth.available, Services.Bluetooth.enabled, Services.Bluetooth.connected)

    iconColor: Services.Bluetooth.enabled ? Theme.foreground : Theme.muted

    onRightClicked: Services.Bluetooth.toggle()
}
