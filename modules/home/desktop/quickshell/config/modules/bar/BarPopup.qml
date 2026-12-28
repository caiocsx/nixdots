import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import qs.core

PanelWindow {
    id: root

    property Item trigger
    readonly property PanelWindow bar: trigger?.QsWindow.window ?? null
    readonly property int padding: content.item?.popupPadding ?? Theme.spacing.xxl
    readonly property PopupWindow childMenu: content.item?.childMenu ?? null
    readonly property bool childMenuOpen: childMenu?.visible ?? false
    readonly property int screenMargin: Theme.spacing.xxl

    visible: !!trigger?.visible && !!bar && content.status === Loader.Ready
    screen: bar?.screen ?? null
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors.top: true
    anchors.left: true
    margins.top: Theme.spacing.md
    margins.left: {
        if (!bar || !trigger)
            return 0;
        const center = trigger.mapToItem(bar.contentItem, trigger.width / 2, 0).x;
        return Math.max(screenMargin, Math.min(center - implicitWidth / 2, bar.width - implicitWidth - screenMargin));
    }

    implicitWidth: content.width + 2 * padding
    implicitHeight: content.height + 2 * padding
    color: "transparent"

    onTriggerChanged: {
        if (!trigger)
            content.sourceComponent = null;
    }

    function toggle(item: Item, menu: Component): void {
        if (childMenuOpen || trigger === item) {
            dismissCurrent();
            return;
        }

        trigger = item;
        content.sourceComponent = menu;
    }

    function dismissCurrent(): void {
        if (childMenuOpen)
            childMenu.back();
        else
            close();
    }

    function close(): void {
        trigger = null;
    }

    HyprlandFocusGrab {
        id: grab

        property bool restarting: false

        // Wait for the popup to have a Wayland surface before adding it to the grab.
        windows: {
            if (root.childMenu?.backingWindowVisible)
                return [root, root.childMenu];
            return root.bar ? [root.bar, root] : [];
        }
        active: root.backingWindowVisible && root.visible && !restarting

        onCleared: {
            if (!root.visible || restarting)
                return;

            // An outside click releases the compositor grab. Reacquire it for the remaining menu.
            restarting = true;
            root.dismissCurrent();
            Qt.callLater(() => grab.restarting = false);
        }
    }

    Connections {
        target: root.trigger

        function onVisibleChanged(): void {
            if (!root.trigger?.visible)
                root.close();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.border
    }

    Shortcut {
        enabled: root.visible
        context: Qt.ApplicationShortcut
        sequence: "Escape"
        autoRepeat: false

        onActivated: root.dismissCurrent()
    }

    Loader {
        id: content

        width: item?.preferredPopupWidth ?? 300
        anchors.centerIn: parent
        focus: true
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.childMenuOpen
        acceptedButtons: Qt.AllButtons

        onPressed: root.dismissCurrent()
    }
}
