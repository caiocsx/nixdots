pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string userHost: (Quickshell.env("USER") || "user") + "@" + hostFile.text().trim()
    readonly property string osName: {
        const match = osFile.text().match(/^PRETTY_NAME="?([^"\n]+)"?/m);
        return (match ? match[1] : "Linux");
    }
    readonly property string uptime: {
        const seconds = parseFloat(uptimeFile.text().split(" ")[0] || "0");
        const hours = Math.floor(seconds / 3600);
        const days = Math.floor(hours / 24);
        return "Uptime:  " + (days ? days + "d " : "") + (hours % 24) + "h " + Math.floor(seconds / 60) % 60 + "m";
    }

    function refreshUptime(): void {
        uptimeFile.reload();
    }

    property string hyprlandVersion: "Hyprland"
    FileView {
        id: hostFile
        path: "/etc/hostname"
        printErrors: false
    }

    FileView {
        id: osFile
        path: "/etc/os-release"
        printErrors: false
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
    }

    Process {
        command: ["hyprctl", "version"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/^Hyprland\s+(\d+\.\d+\.\d+)/m);
                if (match)
                    root.hyprlandVersion = "Hyprland " + match[1];
            }
        }
    }
}
