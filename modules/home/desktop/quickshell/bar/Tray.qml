// System tray (StatusNotifierItem).

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.config

RowLayout {
    id: root

    required property var window
    readonly property bool hasItems: repeater.count > 0
    spacing: 8

    Repeater {
        id: repeater
        model: SystemTray.items

        MouseArea {
            id: item
            required property SystemTrayItem modelData

            implicitWidth: 16
            implicitHeight: 16
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor

            function openMenu() {
                if (!modelData.hasMenu) return;
                const point = item.mapToItem(null, 0, 0);
                menu.anchor.rect.x = point.x;
                menu.anchor.rect.y = point.y;
                menu.anchor.rect.width = item.width;
                menu.anchor.rect.height = item.height + Theme.popupGap;
                menu.open();
            }

            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) openMenu();
                else if (mouse.button === Qt.MiddleButton) modelData.secondaryActivate();
                else if (modelData.onlyMenu) openMenu();
                else modelData.activate();
            }

            onWheel: wheel => {
                const horizontal = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y);
                modelData.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y, horizontal);
            }

            QsMenuAnchor {
                id: menu
                menu: item.modelData.menu
                anchor.window: root.window
                anchor.edges: Edges.Bottom | Edges.Left
                anchor.gravity: Edges.Bottom | Edges.Right
            }

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
            }
        }
    }
}
