pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool visible: true

    readonly property BarPopup popup: BarPopup {}

    onVisibleChanged: {
        if (!visible)
            popup.close();
    }

    function toggle(): void {
        root.visible = !root.visible;
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.toggle();
        }
    }
}
