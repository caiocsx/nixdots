import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography

Rectangle {
    Layout.fillWidth: true
    visible: Network.online
    implicitHeight: detailsGrid.implicitHeight + 4
    color: "transparent"

    GridLayout {
        id: detailsGrid
        anchors.left: parent.left
        anchors.right: parent.right
        columns: 2
        columnSpacing: 16
        rowSpacing: 6

        Repeater {
            model: [
                {
                    k: "Receiving",
                    v: Network.formatRate(Network.rxRateBps)
                },
                {
                    k: "Sending",
                    v: Network.formatRate(Network.txRateBps)
                },
                {
                    k: "Downloaded",
                    v: Network.formatBytes(Network.totalRxBytes)
                },
                {
                    k: "Uploaded",
                    v: Network.formatBytes(Network.totalTxBytes)
                }
            ]
            RowLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: Theme.rowSpacing
                StyledText {
                    text: modelData.k
                    color: Theme.muted
                    font.pixelSize: 11
                    Layout.preferredWidth: 78
                }
                StyledText {
                    Layout.fillWidth: true
                    text: modelData.v
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
