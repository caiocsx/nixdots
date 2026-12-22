pragma Singleton

import QtQuick
import Quickshell

// State for compact click popups opened from bar modules.
Singleton {
    id: root

    property bool open: false
    property bool closing: false
    property string kind: ""
    property Item target: null
    property bool suppressGrab: false

    function show(kind, target) {
        closeTimer.stop();
        root.closing = false;
        root.kind = kind;
        root.target = target;
        root.open = true;
    }

    function toggle(kind, target) {
        if (root.open && root.kind === kind) {
            close();
            return;
        }
        show(kind, target);
    }

    function close() {
        if (!root.open && root.closing)
            return;
        root.open = false;
        root.closing = true;
        closeTimer.restart();
    }

    Timer {
        id: closeTimer
        interval: 210
        onTriggered: {
            root.closing = false;
            root.kind = "";
            root.target = null;
            root.suppressGrab = false;
        }
    }
}
