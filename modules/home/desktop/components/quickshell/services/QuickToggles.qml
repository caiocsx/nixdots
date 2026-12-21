pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Small dashboard controls that share the shell's existing system services.
Singleton {
    id: root

    property bool nightLight: false
    property bool nightLightBusy: false
    property bool nightTarget: false
    property bool nightPrevious: false
    property bool nightCommandFailed: false
    property int nightLightRevision: 0
    readonly property bool caffeine: inhibitor.running

    function toggleCaffeine() {
        inhibitor.running = !inhibitor.running;
    }

    function toggleNightLight() {
        if (nightLightBusy)
            return;
        nightLightBusy = true;
        nightPrevious = nightLight;
        nightTarget = !nightLight;
        nightCommandFailed = false;
        nightLightRevision++;
        // Update the dashboard immediately; roll back only if Hyprland rejects it.
        nightLight = nightTarget;
        nightProc.command = nightTarget ? ["hyprctl", "hyprsunset", "temperature", "4000"] : ["hyprctl", "hyprsunset", "identity"];
        nightProc.running = true;
        nightTimeout.restart();
    }

    Process {
        id: inhibitor
        command: ["systemd-inhibit", "--what=idle:sleep", "--mode=block", "--why=QuickShell caffeine toggle", "sleep", "infinity"]
    }

    Process {
        id: statusProc
        property int requestRevision: 0
        command: ["hyprctl", "hyprsunset", "temperature"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/\b(\d{3,5})\b/);
                if (match && statusProc.requestRevision === root.nightLightRevision)
                    root.nightLight = Number(match[1]) < 5900;
            }
        }
    }

    Process {
        id: nightProc
        stdout: StdioCollector {
            onStreamFinished: if (/error|couldn.t connect|not found|invalid command/i.test(text))
                root.nightCommandFailed = true
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                root.nightCommandFailed = true
        }
        onExited: (code, status) => {
            nightTimeout.stop();
            root.nightLightBusy = false;
            if (code !== 0 || root.nightCommandFailed)
                root.nightLight = root.nightPrevious;
        }
    }

    Timer {
        id: nightTimeout
        interval: 2500
        repeat: false
        onTriggered: {
            if (!nightProc.running)
                return;
            root.nightLight = root.nightPrevious;
            root.nightLightBusy = false;
            nightProc.running = false;
        }
    }

    Component.onCompleted: {
        statusProc.requestRevision = nightLightRevision;
        statusProc.running = true;
    }
    Component.onDestruction: inhibitor.running = false
}
