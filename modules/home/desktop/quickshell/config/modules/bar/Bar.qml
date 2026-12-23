import QtQuick
import Quickshell
import qs.core
import qs.modules.bar.widgets

PanelWindow {
    id: root

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight
    color: "transparent"

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing
        anchors.rightMargin: Theme.spacing

        BarSection {
            anchors.left: parent.left

            Workspaces {
                monitor: root.screen
            }
        }

        BarSection {
            anchors.horizontalCenter: parent.horizontalCenter

            Clock {}
        }

        BarSection {
            anchors.right: parent.right
        }
    }
}
