pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import qs.core

Flow {
    id: root

    required property QsWindow popupWindow

    readonly property int iconCell: 20
    readonly property int maxColumns: 6
    readonly property int columns: Math.max(1, Math.min(icons.count, maxColumns))
    readonly property int popupPadding: Theme.spacing.xl
    readonly property int preferredPopupWidth: columns * iconCell + (columns - 1) * spacing
    readonly property PopupWindow childMenu: contextMenu

    spacing: Theme.spacing.md

    TrayContextMenu {
        id: contextMenu

        anchor.window: root.popupWindow
    }

    Repeater {
        id: icons

        model: SystemTray.items

        TrayItem {
            width: root.iconCell
            height: root.iconCell

            onMenuRequested: contextMenu.openAt(this, modelData.menu)
        }
    }
}
