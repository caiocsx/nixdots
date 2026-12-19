// Clock in the bar: left-click opens the center hub, right-click toggles format.

import QtQuick
import qs.config
import qs.state

BarItem {
    id: root

    required property var barWindow
    property string format: "HH:mm:ss"
    property string altFormat: "HH:mm - MMMM dd, yyyy"
    property bool allowAlternate: true
    property bool alternate: false

    tabular: true
    label: Qt.formatDateTime(ShellState.clock.date, alternate ? altFormat : format)

    onClicked: ShellState.toggleHub(root.barWindow, root, "overview")
    onRightClicked: if (allowAlternate)
        alternate = !alternate
}
