import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.typography

RowLayout {
    Layout.fillWidth: true
    spacing: Theme.sectionSpacing
    SectionHeader {
        text: "SUNRISE " + (Weather.today?.sunrise?.slice(11, 16) ?? "")
    }
    Rectangle {
        id: track
        Layout.fillWidth: true
        implicitHeight: 4
        radius: 2
        color: Theme.border
        Rectangle {
            height: parent.height
            width: parent.width * Weather.solarProgress
            radius: parent.radius
            color: Theme.yellow
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: (track.width - width) * Weather.solarProgress
            width: 10
            height: width
            radius: width / 2
            color: Theme.yellow
        }
    }
    SectionHeader {
        text: "SUNSET " + (Weather.today?.sunset?.slice(11, 16) ?? "")
    }
}
