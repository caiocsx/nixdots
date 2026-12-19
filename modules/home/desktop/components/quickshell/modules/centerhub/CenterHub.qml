// Center hub popup: Overview (weather+calendar), System, Notifications.

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.state
import qs.services
import qs.components

PopupWindow {
    id: popup

    required property var barWindow
    required property Item target

    signal dismissed
    property bool open: false
    readonly property string tab: ShellState.hubTab

    readonly property bool hovered: hover.hovered

    property date today: new Date()
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property date selectedDate: today
    property bool showDay: false

    property int notifTick: 0

    readonly property var dayNames: ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
    readonly property var monthNames: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    readonly property var shortDays: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    readonly property var cells: {
        const first = new Date(year, month, 1);
        const offset = (first.getDay() + 6) % 7;
        const start = new Date(year, month, 1 - offset);
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
            out.push({
                day: d.getDate(),
                current: d.getMonth() === month,
                today: d.toDateString() === today.toDateString(),
                date: d
            });
        }
        return out;
    }

    function shift(n) {
        const d = new Date(year, month + n, 1);
        year = d.getFullYear();
        month = d.getMonth();
    }

    function resetMonth() {
        today = new Date();
        year = today.getFullYear();
        month = today.getMonth();
        selectedDate = today;
        showDay = false;
    }

    function selectDate(d) {
        selectedDate = d;
        year = d.getFullYear();
        month = d.getMonth();
        showDay = true;
    }

    function place() {
        const p = target.mapToItem(null, target.width / 2, target.height);
        const x = Math.round(p.x - implicitWidth / 2);
        const edge = Theme.popupGap;
        const maxX = Math.max(edge, barWindow.width - implicitWidth - edge);
        anchor.rect.x = Math.max(edge, Math.min(x, maxX));
        anchor.rect.y = Math.round(p.y + Theme.popupGap);
    }

    function refreshTab() {
        if (tab === "overview") {
            if (Config.weatherEnabled && !Weather.available)
                Weather.refresh();
        } else if (tab === "system") {
            SystemStats.refresh();
            PowerProfile.refresh();
            GpuStatus.refresh();
            Battery.refresh();
        }
    }

    anchor.window: barWindow
    readonly property bool showWeather: Config.weatherEnabled && Weather.available

    implicitWidth: Math.min(380, Math.max(1, barWindow.width - Theme.popupGap * 2))
    implicitHeight: Math.min(620, body.implicitHeight + 24)
    color: "transparent"

    grabFocus: true
    visible: true

    onVisibleChanged: if (!popup.visible && popup.open)
        popup.dismissed()

    onOpenChanged: {
        if (popup.open) {
            resetMonth();
            place();
            refreshTab();
        }
        Notifications.centerOpen = popup.open && popup.tab === "notifications";
    }
    onTabChanged: {
        if (popup.open)
            refreshTab();
        Notifications.centerOpen = popup.open && popup.tab === "notifications";
    }

    Timer {
        interval: 30000
        repeat: true
        running: popup.open && popup.tab === "notifications"
        onTriggered: popup.notifTick++
    }

    Rectangle {
        id: calendarSurface
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.border
        clip: true
        opacity: popup.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }
        transform: Translate {
            y: popup.open ? 0 : -8
            Behavior on y {
                NumberAnimation {
                    duration: Theme.animSlow
                    easing.type: Easing.OutCubic
                }
            }
        }

        HoverHandler {
            id: hover
        }

        WheelHandler {
            enabled: popup.tab === "overview"
            onWheel: event => popup.shift(event.angleDelta.y > 0 ? -1 : 1)
        }

        Flickable {
            id: flick
            anchors.fill: parent
            anchors.margins: 12
            clip: true
            flickableDirection: Flickable.VerticalFlick
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Repeater {
                        model: [
                            {
                                id: "overview",
                                icon: Icons.overview
                            },
                            {
                                id: "system",
                                icon: Icons.cpu
                            },
                            {
                                id: "notifications",
                                icon: Icons.bell
                            }
                        ]

                        Rectangle {
                            required property var modelData
                            readonly property bool active: popup.tab === modelData.id
                            Layout.fillWidth: true
                            implicitHeight: 32
                            radius: Theme.radiusSmall
                            color: tabMouse.containsMouse || active ? Theme.surface : "transparent"
                            border.width: 1
                            border.color: active ? Theme.border : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: modelData.icon
                                color: active ? Theme.text : Theme.muted
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize - 2
                            }

                            Rectangle {
                                visible: modelData.id === "notifications" && Notifications.count > 0 && !active
                                width: 6
                                height: 6
                                radius: 3
                                color: Theme.accent
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: 6
                                anchors.rightMargin: 8
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                height: 2
                                radius: 1
                                color: active ? Theme.accent : "transparent"
                            }

                            MouseArea {
                                id: tabMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.openHubTab(modelData.id, popup.barWindow, popup.target)
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.border
                }

                // ── Overview tab ─────────────────────────────────────
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    visible: popup.tab === "overview"

                    RowLayout {
                        Layout.fillWidth: true
                        visible: popup.showWeather
                        spacing: 12

                        Text {
                            text: Weather.icon
                            color: Theme.accent
                            font.family: Theme.iconFont
                            font.pixelSize: 42
                            opacity: Weather.loading ? 0.5 : 1
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Weather.refresh()
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                spacing: 8
                                Text {
                                    text: Math.round(Weather.temp) + "°"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: 30
                                    font.bold: true
                                }
                                ColumnLayout {
                                    spacing: 0
                                    Text {
                                        text: Weather.description
                                        color: Theme.text
                                        font.family: Theme.font
                                        font.pixelSize: Theme.fontSize - 1
                                    }
                                    Text {
                                        text: Weather.loading ? "updating…" : Weather.city
                                        color: Theme.muted
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        Layout.maximumWidth: 170
                                    }
                                }
                            }

                            Text {
                                text: "feels " + Math.round(Weather.feels) + "°   ·   " + Weather.humidity + "%   ·   " + Math.round(Weather.wind) + " km/h"
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Theme.border
                        visible: popup.showWeather
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Rectangle {
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            radius: Theme.radiusSmall
                            color: prevMouse.containsMouse ? Theme.surface : "transparent"
                            border.width: 1
                            border.color: prevMouse.containsMouse ? Theme.border : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "‹"
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 22
                            }
                            MouseArea {
                                id: prevMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.shift(-1)
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignLeft
                            text: popup.monthNames[popup.month] + " " + popup.year
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize + 3
                            font.bold: true
                        }

                        Rectangle {
                            Layout.preferredWidth: 48
                            Layout.preferredHeight: 30
                            radius: Theme.radiusSmall
                            color: todayMouse.containsMouse ? Theme.surface : "transparent"
                            border.width: 1
                            border.color: todayMouse.containsMouse ? Theme.border : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "Today"
                                color: Theme.accent
                                font.family: Theme.font
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                id: todayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.resetMonth()
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            radius: Theme.radiusSmall
                            color: nextMouse.containsMouse ? Theme.surface : "transparent"
                            border.width: 1
                            border.color: nextMouse.containsMouse ? Theme.border : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "›"
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 22
                            }
                            MouseArea {
                                id: nextMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.shift(1)
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        columnSpacing: 4
                        rowSpacing: 4

                        Repeater {
                            model: popup.dayNames
                            Text {
                                required property string modelData
                                required property int index
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: index >= 5 ? Theme.rose : Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 11
                                font.bold: true
                            }
                        }

                        Repeater {
                            model: popup.cells
                            Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool selected: popup.showDay && modelData.date.toDateString() === popup.selectedDate.toDateString()

                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                radius: Theme.radiusSmall
                                color: selected || (modelData.today && !popup.showDay) ? Theme.accent : dayMouse.containsMouse ? Theme.surface2 : "transparent"
                                border.width: modelData.today && popup.showDay && !selected ? 1 : 0
                                border.color: Theme.accent

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.day
                                    color: selected || (modelData.today && !popup.showDay) ? Theme.accentFg : !modelData.current ? Theme.muted : index % 7 >= 5 ? Theme.rose : Theme.text
                                    opacity: modelData.current ? 1 : 0.5
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    font.bold: selected || modelData.today
                                }

                                MouseArea {
                                    id: dayMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: popup.selectDate(modelData.date)
                                }
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.formatDate(popup.selectedDate, "dddd, d MMMM yyyy")
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 12
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Theme.border
                        visible: popup.showWeather
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: popup.showWeather
                        spacing: 8

                        Repeater {
                            model: Weather.daily
                            ColumnLayout {
                                required property var modelData
                                required property int index
                                Layout.fillWidth: true
                                spacing: 4

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 2
                                    radius: 0
                                    color: index === 0 ? Theme.accent : Theme.surface2
                                }

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: index === 0 ? "Today" : popup.shortDays[modelData.date.getDay()]
                                    color: index === 0 ? Theme.text : Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 11
                                    font.bold: index === 0
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Weather.iconFor(modelData.code, true)
                                    color: Theme.accent
                                    font.family: Theme.iconFont
                                    font.pixelSize: 21
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Math.round(modelData.max) + "°"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 2
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Math.round(modelData.min) + "°"
                                    color: Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    visible: modelData.rain >= 30
                                    text: modelData.rain + "%"
                                    color: Theme.rose
                                    font.family: Theme.font
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }
                }

                // ── System tab ───────────────────────────────────────
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: popup.tab === "system"

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: cpuCol.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        ColumnLayout {
                            id: cpuCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 6
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: Icons.cpu
                                    color: Theme.accent
                                    font.family: Theme.iconFont
                                    font.pixelSize: Theme.iconSize
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: "CPU"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                }
                                Text {
                                    text: Math.round(SystemStats.cpu * 100) + "%"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 3
                                radius: 0
                                color: Theme.border
                                Rectangle {
                                    width: parent.width * Math.min(1, SystemStats.cpu)
                                    height: parent.height
                                    radius: 0
                                    color: SystemStats.cpu > 0.8 ? Theme.rose : Theme.accent
                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }
                            }
                            Text {
                                text: SystemStats.temp > 0 ? "Temperature: " + SystemStats.temp + " °C" : "Temperature: n/a"
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 12
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: ramCol.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        ColumnLayout {
                            id: ramCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 6
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: Icons.memory
                                    color: Theme.accent
                                    font.family: Theme.iconFont
                                    font.pixelSize: Theme.iconSize
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: "RAM"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                }
                                Text {
                                    text: Math.round(SystemStats.mem * 100) + "%"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 3
                                radius: 0
                                color: Theme.border
                                Rectangle {
                                    width: parent.width * Math.min(1, SystemStats.mem)
                                    height: parent.height
                                    radius: 0
                                    color: SystemStats.mem > 0.85 ? Theme.rose : Theme.accent
                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }
                            }
                            Text {
                                text: SystemStats.formatKiB(SystemStats.memUsed) + " / " + SystemStats.formatKiB(SystemStats.memTotal)
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 12
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: gpuCol.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        ColumnLayout {
                            id: gpuCol
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 6
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: Icons.cpu
                                    color: Theme.accent
                                    font.family: Theme.iconFont
                                    font.pixelSize: Theme.iconSize
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: "GPU"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                }
                                Text {
                                    text: GpuStatus.available ? GpuStatus.utilization + "%" : "n/a"
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 3
                                radius: 0
                                color: Theme.border
                                Rectangle {
                                    width: parent.width * Math.min(1, GpuStatus.utilization / 100)
                                    height: parent.height
                                    radius: 0
                                    color: GpuStatus.running ? Theme.accent : Theme.muted
                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }
                            }
                            Text {
                                text: GpuStatus.summary
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: Theme.border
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

                    RowLayout {
                        Layout.fillWidth: true
                        Item {
                            Layout.fillWidth: true
                        }
                        TextButton {
                            text: "btop"
                            onClicked: {
                                Quickshell.execDetached(["kitty", "-e", "btop"]);
                                ShellState.dismissHub();
                            }
                        }
                    }
                }

                // ── Notifications tab ────────────────────────────────
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    visible: popup.tab === "notifications"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: "NOTIFICATIONS"
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 10
                            font.letterSpacing: 1.2
                        }

                        TextButton {
                            text: Notifications.dnd ? "DND On" : "DND Off"
                            primary: Notifications.dnd
                            onClicked: Notifications.toggleDnd()
                        }

                        TextButton {
                            text: "Clear all"
                            enabled: Notifications.count > 0
                            onClicked: Notifications.clearAll()
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 24
                        visible: Notifications.count === 0

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 24
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Icons.bellOutline
                            color: Theme.muted
                            font.family: Theme.iconFont
                            font.pixelSize: 34
                            opacity: 0.6
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: "No notifications"
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                                font.bold: true
                            }
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: Notifications.dnd ? "Do not disturb is on." : "You're all caught up."
                                color: Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 12
                                wrapMode: Text.Wrap
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 24
                        }
                    }

                    Repeater {
                        model: Notifications.groups

                        ColumnLayout {
                            id: group
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: group.modelData.app
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    visible: group.modelData.items.length > 1
                                    text: String(group.modelData.items.length)
                                    color: Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 10
                                }

                                TextButton {
                                    text: "Clear"
                                    onClicked: group.modelData.items.slice().forEach(n => Notifications.dismiss(n))
                                }
                            }

                            Repeater {
                                model: group.modelData.items

                                NotifCard {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    compact: true
                                    notif: modelData
                                    refreshTick: popup.notifTick
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
