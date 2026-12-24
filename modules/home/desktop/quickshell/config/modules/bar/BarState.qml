pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool visible: true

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
