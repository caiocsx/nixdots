import QtQuick
import qs.components
import qs.core
import qs.services as Services

IconButton {
    enabled: Services.Bluetooth.available
    acceptedButtons: Qt.RightButton

    icon: {
        if (!Services.Bluetooth.available)
            return Icons.bluetoothNoController;

        if (!Services.Bluetooth.enabled)
            return Icons.bluetoothOff;

        return Services.Bluetooth.connected ? Icons.bluetoothConnected : Icons.bluetooth;
    }

    iconColor: Services.Bluetooth.enabled ? Theme.foreground : Theme.muted

    onRightClicked: Services.Bluetooth.toggle()
}
