pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Notification state backed by SwayNC (`swaync-client -swb`).
Singleton {
    id: root

    property int count: 0
    property bool dnd: false
    property bool inhibited: false
    property string alt: "none"

    function toggleCenter() {
        Quickshell.execDetached(["swaync-client", "-t", "-sw"]);
    }

    function toggleDnd() {
        Quickshell.execDetached(["swaync-client", "-d", "-sw"]);
    }

    function clearAll() {
        Quickshell.execDetached(["swaync-client", "-C", "-sw"]);
    }

    Process {
        id: subProc
        command: ["swaync-client", "-swb"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const line = data.trim();
                if (!line)
                    return;
                try {
                    const j = JSON.parse(line);
                    root.count = parseInt(j.text) || 0;
                    root.alt = j.alt ?? "none";
                    root.dnd = root.alt.startsWith("dnd");
                    root.inhibited = root.alt.includes("inhibited");
                } catch (e) {}
            }
        }
        onExited: restartTimer.restart()
    }

    Timer {
        id: restartTimer
        interval: 2000
        onTriggered: subProc.running = true
    }
}
