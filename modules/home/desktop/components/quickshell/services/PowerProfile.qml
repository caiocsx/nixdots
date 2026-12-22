pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower as Power
import qs.config

Singleton {
    id: root

    readonly property var modes: ({
            "power-saver": Power.PowerProfile.PowerSaver,
            "balanced": Power.PowerProfile.Balanced,
            "performance": Power.PowerProfile.Performance
        })
    readonly property bool available: Config.powerProfilesEnabled && current !== ""
    readonly property string current: Object.keys(modes).find(key => modes[key] === Power.PowerProfiles.profile) ?? ""
    readonly property var profiles: !available ? [] : Object.keys(modes).filter(key => key !== "performance" || Power.PowerProfiles.hasPerformanceProfile)
    property string requested: ""
    readonly property bool applying: requested !== ""
    property string error: ""

    function pretty(p) {
        return {
            "power-saver": "Power saver",
            "balanced": "Balanced",
            "performance": "Performance"
        }[p] ?? p;
    }

    function set(p) {
        if (applying || !profiles.includes(p) || current === p)
            return;
        error = "";
        requested = p;
        deadline.restart();
        Power.PowerProfiles.profile = modes[p];
    }

    onCurrentChanged: if (applying && current === requested) {
        deadline.stop();
        requested = "";
    }

    Timer {
        id: deadline
        interval: 5000
        onTriggered: {
            root.requested = "";
            root.error = "Could not switch power profile.";
        }
    }
}
