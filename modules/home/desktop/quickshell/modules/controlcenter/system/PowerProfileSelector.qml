pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls
import qs.components.typography

ColumnLayout {
    Layout.fillWidth: true
    spacing: Theme.sectionSpacing
    SectionHeader {
        text: "POWER PROFILE"
    }

    RowLayout {
        visible: PowerProfile.available
        Layout.fillWidth: true
        spacing: Theme.compactSpacing
        Repeater {
            model: PowerProfile.profiles
            QuickToggle {
                required property string modelData
                Layout.preferredWidth: 1
                icon: modelData === "performance" ? Icons.speed : modelData === "power-saver" ? Icons.leaf : Icons.balance
                label: PowerProfile.pretty(modelData)
                checked: modelData === PowerProfile.current
                busy: PowerProfile.applying
                onToggled: PowerProfile.set(modelData)
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        visible: !PowerProfile.available || PowerProfile.error !== ""
        text: PowerProfile.error || "Power profile service unavailable"
        color: PowerProfile.error ? Theme.danger : Theme.muted
        font.pixelSize: 12
        wrapMode: Text.Wrap
    }
}
