import QtQuick
import qs.components
import qs.core
import qs.services as Services

IconButton {
    enabled: Services.Network.wifiAvailable
    acceptedButtons: Qt.RightButton
    iconSize: Theme.font.lg - 1

    icon: {
        if (Services.Network.ethernetConnected)
            return Icons.ethernet;

        if (!Services.Network.wifiEnabled)
            return Icons.wifiOff;

        if (!Services.Network.wifiConnected)
            return Icons.wifiLevels[0];

        const levels = Icons.wifiLevels;
        const index = Math.round(Services.Network.strength * (levels.length - 1));

        return levels[index];
    }

    iconColor: Services.Network.connected ? Theme.foreground : Theme.muted

    onRightClicked: Services.Network.toggleWifi()
}
