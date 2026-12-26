import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import qs.core

PanelWindow {
    id: root

    property Item trigger
    readonly property PanelWindow bar: trigger?.QsWindow.window ?? null
    readonly property int padding: Theme.spacing.xxl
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
        if (trigger === item) {
            close();
            return;
        }

        trigger = item;
        content.sourceComponent = menu;
    }

    function close(): void {
        trigger = null;
    }

    HyprlandFocusGrab {
        windows: root.bar ? [root.bar, root] : []
        active: root.backingWindowVisible && root.visible

        onCleared: root.close()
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

        onActivated: root.close()
    }

    Loader {
        id: content

        width: 360
        anchors.centerIn: parent
        focus: true
    }
}
