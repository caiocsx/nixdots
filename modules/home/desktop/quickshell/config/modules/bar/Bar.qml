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

    visible: BarState.visible
    implicitHeight: 36
    color: "transparent"

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.xl
        anchors.rightMargin: Theme.spacing.xl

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

            Audio {}
            Bluetooth {}
            Network {}
        }
    }
}
