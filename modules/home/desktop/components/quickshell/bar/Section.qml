// One group of modules (left, center, or right).

import QtQuick
import QtQuick.Layouts

Item {
    id: sec

    required property var specs
    required property var monitor
    required property var window
    required property var layout

    visible: specs.length > 0
    implicitWidth: row.implicitWidth
    implicitHeight: layout.height

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: sec.specs

            Module {
                required property string modelData
                spec: modelData
                monitor: sec.monitor
                window: sec.window
                layout: sec.layout
            }
        }
    }
}
