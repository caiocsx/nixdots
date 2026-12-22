import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography

Rectangle {
    id: knownCard
    required property var modelData
    required property bool selected
    signal select(string ssid)
    Layout.fillWidth: true
    implicitHeight: knownCol.implicitHeight + 14
    color: "transparent"

    ColumnLayout {
        id: knownCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 8
        anchors.rightMargin: 0
        spacing: Theme.rowSpacing
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.cardSpacing
            IconText {
                text: Icons.wifiStrength[Math.min(4, Math.floor(knownCard.modelData.signalStrength * 5))]
                color: knownCard.modelData.connected ? Theme.accent : Theme.subtext
                font.pixelSize: 16
            }
            StyledText {
                Layout.fillWidth: true
                text: knownCard.modelData.name
                font.pixelSize: Theme.fontSize - 1
                elide: Text.ElideRight
            }
            IconText {
                visible: Network.secure(knownCard.modelData)
                text: Icons.lock
                color: Theme.muted
                font.pixelSize: 13
            }
            StyledText {
                visible: knownCard.modelData.connected
                text: "CONNECTED"
                color: Theme.accent
                font.pixelSize: 9
                font.letterSpacing: 0.5
            }
            TextButton {
                visible: !knownCard.modelData.connected
                text: Network.connecting === knownCard.modelData.name ? "…" : "Connect"
                enabled: Network.connecting === "" && !Network.busy
                onClicked: Network.connect(knownCard.modelData, "")
            }
            TextButton {
                visible: knownCard.modelData.connected
                text: "Disconnect"
                enabled: Network.connecting === "" && !Network.busy
                onClicked: Network.disconnect()
            }
            TextButton {
                text: Icons.trash
                enabled: !Network.busy && Network.connecting === ""
                onClicked: Network.forget(knownCard.modelData)
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        z: -1
        cursorShape: Qt.PointingHandCursor
        onClicked: select(knownCard.selected ? "" : knownCard.modelData.name)
    }
}
