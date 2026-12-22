import qs.services
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components.typography
import qs.modules.controlcenter

ControlCard {
    id: root
    Timer {
        interval: 60000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: SystemInfo.refreshUptime()
    }
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: Math.max(122, systemInfo.implicitHeight + 2 * Theme.popupPadding)
    ColumnLayout {
        id: systemInfo
        anchors.fill: parent
        anchors.margins: Theme.popupPadding
        spacing: 5
        StyledText {
            Layout.fillWidth: true
            text: SystemInfo.userHost
            font.bold: true
        }
        StyledText {
            Layout.fillWidth: true
            text: SystemInfo.osName
            color: Theme.subtext
            font.pixelSize: 12
        }
        StyledText {
            Layout.fillWidth: true
            text: SystemInfo.hyprlandVersion
            color: Theme.subtext
            font.pixelSize: 12
        }
        StyledText {
            text: SystemInfo.uptime
            color: Theme.muted
            font.pixelSize: 12
        }
    }
}
