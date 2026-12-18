import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config
import qs.state
import qs.services

ColumnLayout {
    property var popupWindow: null
    spacing: 6

    Repeater {
        id: trayRepeater
        model: SystemTray.items

        Rectangle {
            id: itemRow
            required property var modelData
            readonly property bool hasMenu: !!modelData.hasMenu
            Layout.fillWidth: true
            implicitHeight: 40
            radius: Theme.radiusSmall
            color: mouse.containsMouse ? Theme.surface : "transparent"

            function openMenu() {
                if (!hasMenu) return;
                const p = itemRow.mapToItem(null, 0, itemRow.height);
                menu.anchor.rect.x = p.x;
                menu.anchor.rect.y = p.y;
                menu.anchor.rect.width = itemRow.width;
                menu.anchor.rect.height = 6;
                menu.open();
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: m => {
                    if (m.button === Qt.RightButton || itemRow.modelData.onlyMenu) itemRow.openMenu();
                    else { itemRow.modelData.activate(); PopupState.close(); }
                }
                onWheel: wheel => {
                    const horizontal = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y);
                    itemRow.modelData.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y, horizontal);
                }
            }

            IconImage { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: itemRow.modelData.icon }
            Text { anchors.left: parent.left; anchors.leftMargin: 36; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: itemRow.modelData.title || itemRow.modelData.id; color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1; elide: Text.ElideRight }

            QsMenuAnchor { id: menu; menu: itemRow.modelData.menu; anchor.window: popupWindow; anchor.edges: Edges.Bottom | Edges.Left; anchor.gravity: Edges.Bottom | Edges.Right }
        }
    }

    Text { Layout.fillWidth: true; visible: trayRepeater.count === 0; text: "No tray items"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter }
}
