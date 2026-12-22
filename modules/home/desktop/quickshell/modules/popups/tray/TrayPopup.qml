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

    readonly property int iconCell: 20
    readonly property int iconSize: 14
    readonly property int iconGap: 6
    readonly property int maxCols: 6
    readonly property int itemCount: SystemTray.items.values.length
    readonly property int cols: Math.max(1, Math.min(itemCount, maxCols))
    readonly property int rows: Math.max(1, Math.ceil(itemCount / maxCols))
    readonly property int contentWidth: cols * iconCell + Math.max(0, cols - 1) * iconGap
    readonly property int preferredPopupWidth: contentWidth + 24

    spacing: 0

    onItemCountChanged: {
        if (itemCount === 0 && PopupState.open && PopupState.kind === "tray")
            PopupState.close();
    }

    TrayMenu {
        id: trayMenu
        onVisibleChanged: PopupState.suppressGrab = visible
    }

    Flow {
        id: trayFlow
        Layout.preferredWidth: root.contentWidth
        Layout.preferredHeight: root.rows * root.iconCell + Math.max(0, root.rows - 1) * root.iconGap
        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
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
                    width: root.iconSize
                    height: root.iconSize
                    source: item.modelData.icon
                    opacity: item.containsMouse ? 1 : 0.85
                }
            }
        }
    }
}
