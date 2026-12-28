import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components
import qs.modules.bar.menus.audio
import qs.modules.bar.menus.bluetooth
import qs.modules.bar.menus.network
import qs.modules.bar.menus.tray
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
        anchors.leftMargin: Theme.spacing.xxl
        anchors.rightMargin: Theme.spacing.xxl

        Section {
            anchors.left: parent.left

            Workspaces {
                monitor: root.screen
            }
        }

        Section {
            anchors.horizontalCenter: parent.horizontalCenter

            Clock {}
        }

        Section {
            anchors.right: parent.right

            Tray {
                id: tray

                onClicked: BarState.popup.toggle(tray, trayMenu)
            }

            Audio {
                id: audio

                onClicked: BarState.popup.toggle(audio, audioMenu)
            }

            Bluetooth {
                id: bluetooth

                onClicked: BarState.popup.toggle(bluetooth, bluetoothMenu)
            }

            Network {
                id: network

                onClicked: BarState.popup.toggle(network, networkMenu)
            }
        }
    }

    component Section: RowLayout {
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.sm
    }

    Component {
        id: trayMenu

        TrayMenu {
            popupWindow: BarState.popup
        }
    }

    Component {
        id: audioMenu

        AudioMenu {}
    }

    Component {
        id: bluetoothMenu

        BluetoothMenu {}
    }

    Component {
        id: networkMenu

        NetworkMenu {}
    }
}
