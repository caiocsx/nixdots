pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography

ColumnLayout {
    id: root
    property string selectedSsid: ""
    spacing: Theme.sectionSpacing

    function refresh() {
        Network.scan();
    }

    NetworkHeader {}
    TrafficStats {}
    Rectangle {
        Layout.fillWidth: true
        height: 1
        color: Theme.border
        visible: Network.hasWifi
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: errText.implicitHeight + 14
        visible: Network.error !== ""
        color: Theme.cardSurface
        border.color: Theme.danger
        radius: Theme.radiusSmall
        StyledText {
            id: errText
            anchors.fill: parent
            anchors.margins: Theme.cardPadding
            text: Network.error
            color: Theme.danger
            font.pixelSize: 12
            wrapMode: Text.Wrap
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Network.hasWifi && Network.enabled && Network.knownNetworks.length > 0
        SectionHeader {
            Layout.fillWidth: true
            text: "KNOWN NETWORKS"
        }
    }

    Repeater {
        model: Network.enabled ? Network.knownNetworks : []
        delegate: KnownNetworkRow {
            selected: root.selectedSsid === modelData.name
            onSelect: ssid => root.selectedSsid = ssid
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Network.hasWifi && Network.enabled
        SectionHeader {
            Layout.fillWidth: true
            text: "OTHER NETWORKS"
        }
        TextButton {
            text: Icons.refresh
            enabled: Network.enabled && !Network.scanning && !Network.busy
            onClicked: Network.scan()
        }
    }

    Repeater {
        model: Network.otherNetworks
        delegate: AvailableNetworkRow {
            selected: root.selectedSsid === modelData.name
            onSelect: ssid => root.selectedSsid = ssid
        }
    }
}
