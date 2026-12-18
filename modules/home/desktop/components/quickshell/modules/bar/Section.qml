// A row of bar modules laid out from a list of spec strings.

import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
    id: root

    required property var specs
    required property var monitor
    required property var window
    required property var layout

    spacing: 4

    Repeater {
        model: root.specs

        Module {
            required property string modelData
            spec: modelData
            monitor: root.monitor
            window: root.window
            layout: root.layout
        }
    }
}
