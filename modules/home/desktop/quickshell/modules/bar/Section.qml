pragma ComponentBehavior: Bound

// A row of bar modules laid out from a list of spec strings.

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config

RowLayout {
    id: root

    required property var specs
    required property ShellScreen monitor

    spacing: 4

    Repeater {
        model: root.specs

        Module {
            required property string modelData
            spec: modelData
            monitor: root.monitor
        }
    }
}
