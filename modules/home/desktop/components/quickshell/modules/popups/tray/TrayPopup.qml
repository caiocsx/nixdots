import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config
import qs.state
import qs.components.containers

ColumnLayout {
    id: root
    property var popupWindow: null

    readonly property int iconCell: 24
    readonly property int iconGap: 8
    readonly property int maxCols: 5
    readonly property int itemCount: SystemTray.items.values.length
    readonly property int cols: Math.max(1, Math.min(itemCount, maxCols))
    readonly property int preferredPopupWidth: Math.max(96, cols * iconCell + Math.max(0, cols - 1) * iconGap + 24)

    spacing: 0

    TrayMenu {
        id: trayMenu
        onVisibleChanged: PopupState.suppressGrab = visible
    }

    Flow {
        id: trayFlow
        Layout.fillWidth: true
        Layout.preferredWidth: root.cols * root.iconCell + Math.max(0, root.cols - 1) * root.iconGap
        spacing: root.iconGap

        Repeater {
            id: trayRepeater
            model: SystemTray.items

            MouseArea {
                id: item
                required property SystemTrayItem modelData

                width: root.iconCell
                height: root.iconCell
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor

                function openMenu() {
                    if (!modelData.hasMenu)
                        return;
                    trayMenu.openAt(item, popupWindow, modelData.menu);
                }

                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton || modelData.onlyMenu)
                        openMenu();
                    else if (mouse.button === Qt.MiddleButton)
                        modelData.secondaryActivate();
                    else
                        modelData.activate();
                }

                onWheel: wheel => {
                    const horizontal = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y);
                    modelData.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y, horizontal);
                }

                IconImage {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: item.modelData.icon
                    opacity: item.containsMouse ? 1 : 0.85
                }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        visible: trayRepeater.count === 0
        text: "No tray items"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
    }
}
