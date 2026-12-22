import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.containers

ColumnLayout {
    id: batteryPage
    spacing: Theme.cardSpacing

    Timer {
        interval: 3000
        repeat: true
        running: batteryPage.visible
        onTriggered: GpuStatus.refresh()
    }

    function refresh() {
        GpuStatus.refresh();
    }

    ListRow {
        icon: Icons.cpu
        title: GpuStatus.running ? "GPU running" : GpuStatus.available ? "GPU idle" : "GPU status unavailable"
        sub: GpuStatus.summary
        trailing: GpuStatus.available ? GpuStatus.utilization + "%" : ""
        active: GpuStatus.running
        interactive: false
    }

    ListRow {
        icon: Battery.charging ? Icons.charging : Icons.battery
        title: Battery.percent + "%"
        sub: Battery.status || "Battery"
        trailing: Battery.timeLeft
        active: true
        interactive: false
    }

    Text {
        Layout.fillWidth: true
        text: "Power draw: " + Battery.watts.toFixed(1) + " W"
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 2
    }

    Text {
        visible: !PowerProfile.available
        text: "Power profile service unavailable"
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 2
    }

    Repeater {
        model: PowerProfile.profiles
        ListRow {
            icon: modelData === "performance" ? Icons.speed : modelData === "power-saver" ? Icons.leaf : Icons.balance
            title: PowerProfile.pretty(modelData)
            active: modelData === PowerProfile.current
            busy: PowerProfile.applying
            onClicked: PowerProfile.set(modelData)
        }
    }

    Text {
        visible: PowerProfile.error !== ""
        text: PowerProfile.error
        color: Theme.danger
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 2
    }
}
