import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

ColumnLayout {
    id: root
    property date today: new Date()
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property date selectedDate: today
    property bool showDay: false

    readonly property var dayNames: ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
    readonly property var monthNames: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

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


    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.popupPadding

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.rowSpacing

        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 40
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
                onClicked: root.shift(-1)
            }
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignLeft
            text: root.monthNames[root.month] + " " + root.year
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize + 3
            font.bold: true
        }

        Rectangle {
            Layout.preferredWidth: 58
            Layout.preferredHeight: 40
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
                onClicked: root.resetMonth()
            }
        }

        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 40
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
                onClicked: root.shift(1)
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 7
        columnSpacing: Theme.cardSpacing
        rowSpacing: Theme.cardSpacing

        Repeater {
            model: root.dayNames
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
            model: root.cells
            Rectangle {
                required property var modelData
                required property int index
                readonly property bool selected: root.showDay && modelData.date.toDateString() === root.selectedDate.toDateString()

                Layout.fillWidth: true
                Layout.preferredHeight: 59
                radius: Theme.radiusSmall
                color: selected || (modelData.today && !root.showDay) ? Theme.accent : dayMouse.containsMouse ? Theme.surface2 : "transparent"
                border.width: modelData.today && root.showDay && !selected ? 1 : 0
                border.color: Theme.accent

                Text {
                    anchors.centerIn: parent
                    text: modelData.day
                    color: selected || (modelData.today && !root.showDay) ? Theme.accentFg : !modelData.current ? Theme.muted : index % 7 >= 5 ? Theme.rose : Theme.text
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
                    onClicked: root.selectDate(modelData.date)
                }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: Qt.formatDate(root.selectedDate, "dddd, d MMMM yyyy")
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: 12
    }
}
