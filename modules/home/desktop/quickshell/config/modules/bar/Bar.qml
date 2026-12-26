import Quickshell
import QtQuick
import qs.core
import qs.modules.bar.menus.audio
import qs.modules.bar.menus.bluetooth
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

    Component {
        id: audioMenu

        AudioMenu {}
    }

    Component {
        id: bluetoothMenu

        BluetoothMenu {}
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.xxl
        anchors.rightMargin: Theme.spacing.xxl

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

            Audio {
                id: audio

                onClicked: BarState.popup.toggle(audio, audioMenu)
            }

            Bluetooth {
                id: bluetooth

                onClicked: BarState.popup.toggle(bluetooth, bluetoothMenu)
            }

            Network {}
        }
    }
}
