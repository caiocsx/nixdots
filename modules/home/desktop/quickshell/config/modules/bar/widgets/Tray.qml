import Quickshell.Services.SystemTray
import QtQuick
import qs.core
import qs.components

IconButton {
    visible: SystemTray.items.values.length > 0
    acceptedButtons: Qt.LeftButton
    icon: Icons.chevronDown
    iconSize: Theme.font.xl
    Accessible.name: "System tray"
}
