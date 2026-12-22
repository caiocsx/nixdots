pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.state
import qs.services

PopupWindow {
    id: popup

    required property QsWindow barWindow
    required property Item target

    signal dismissed
    property bool open: false
    readonly property string tab: ShellState.controlCenterTab

    function place() {
        const p = target.mapToItem(null, target.width / 2, target.height);
        const x = Math.round(p.x - implicitWidth / 2);
        const edge = Theme.popupGap;
        const maxX = Math.max(edge, barWindow.width - implicitWidth - edge);
        anchor.rect.x = Math.max(edge, Math.min(x, maxX));
        anchor.rect.y = Math.round(p.y + Theme.popupGap);
    }

    anchor.window: barWindow

    implicitWidth: Math.min(580, Math.max(1, barWindow.width - Theme.popupGap * 2))
    implicitHeight: Theme.controlCenterHeight
    color: "transparent"

    // Let Hyprland handle outside clicks without requesting an xdg popup grab.
    readonly property bool useHyprlandGrab: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    grabFocus: !useHyprlandGrab
    visible: true

    HyprlandFocusGrab {
        windows: [popup]
        active: popup.useHyprlandGrab && popup.open && popup.visible
        onCleared: if (popup.open)
            popup.dismissed()
    }

    onVisibleChanged: if (!popup.visible && popup.open)
        popup.dismissed()

    onTabChanged: viewport.contentY = 0

    onOpenChanged: if (open)
        place()

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.cardBorder
        clip: true
        opacity: popup.open ? 1 : 0

        Shortcut {
            sequence: "Esc"
            context: Qt.WindowShortcut
            autoRepeat: false
            enabled: popup.open && !PopupState.open && !home.playerMenuOpen
            onActivated: popup.dismissed()
        }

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

        WheelHandler {
            enabled: popup.tab === "calendar"
            onWheel: event => calendar.shift(event.angleDelta.y > 0 ? -1 : 1)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.popupPadding
            spacing: Theme.sectionSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.compactSpacing

                Repeater {
                    model: [
                        {
                            id: "home",
                            icon: Icons.overview
                        },
                        {
                            id: "calendar",
                            icon: String.fromCodePoint(0xF00ED)
                        },
                        {
                            id: "weather",
                            icon: Weather.icon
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
                        implicitHeight: Theme.controlHeight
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
                            onClicked: ShellState.openControlCenterTab(modelData.id, popup.target)
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            Flickable {
                id: viewport
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                flickableDirection: Flickable.VerticalFlick
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: body.implicitHeight

                ColumnLayout {
                    id: body
                    width: viewport.width
                    spacing: 0

                    HomeTab {
                        id: home
                        visible: popup.tab === "home"
                    }
                    CalendarTab {
                        id: calendar
                        visible: popup.tab === "calendar"
                    }
                    WeatherTab {
                        visible: popup.tab === "weather"
                    }
                    SystemTab {
                        visible: popup.tab === "system"
                    }
                    NotificationsTab {
                        pageHeight: viewport.height
                        visible: popup.tab === "notifications"
                    }
                }
            }
        }
    }
}
