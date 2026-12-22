// Compact click popup host for bar modules, anchored under the trigger item.

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.state
import "network"
import "bluetooth"
import "audio"
import "brightness"
import "battery"
import "window"
import "tray"

PopupWindow {
    id: popup

    required property QsWindow barWindow
    required property Item target
    readonly property bool requestedOpen: PopupState.open && PopupState.kind !== ""

    readonly property string title: ({
            network: "Network",
            volume: "Sound",
            brightness: "Brightness",
            battery: "Battery",
            bluetooth: "Bluetooth",
            window: "Window",
            tray: "System tray"
        })[PopupState.kind] ?? PopupState.kind

    readonly property real defaultWidth: 340
    readonly property real contentPreferredWidth: {
        const item = contentLoader.item;
        if (item && item.preferredPopupWidth !== undefined)
            return Number(item.preferredPopupWidth);
        if (PopupState.kind === "tray")
            return 120;
        return defaultWidth;
    }

    function place() {
        const point = target.mapToItem(null, target.width / 2, target.height);
        const x = Math.round(point.x - implicitWidth / 2);
        const edge = Theme.popupGap;
        const maxX = Math.max(edge, barWindow.width - implicitWidth - edge);
        anchor.rect.x = Math.max(edge, Math.min(x, maxX));
        anchor.rect.y = Math.round(point.y + Theme.popupGap);
    }

    function componentFor(kind) {
        return ({
                network: networkComponent,
                volume: audioComponent,
                brightness: brightnessComponent,
                battery: batteryComponent,
                bluetooth: bluetoothComponent,
                window: windowComponent,
                tray: trayComponent
            })[kind] ?? null;
    }

    function refreshCurrent() {
        if (contentLoader.item && contentLoader.item.refresh)
            contentLoader.item.refresh();
    }

    anchor.window: barWindow
    visible: popup.requestedOpen || popupSurface.opacity > 0
    implicitWidth: Math.min(contentPreferredWidth, Math.max(1, barWindow.width - Theme.popupGap * 2))
    implicitHeight: Math.min(Theme.popupMaxHeight, body.implicitHeight + 2 * Theme.popupInset)
    color: "transparent"

    onImplicitWidthChanged: if (visible && popup.requestedOpen)
        place()
    onVisibleChanged: if (visible && popup.requestedOpen) {
        place();
    }

    Connections {
        target: PopupState
        function onOpenChanged() {
            if (popup.requestedOpen) {
                popup.place();
                popup.refreshCurrent();
            }
        }
        function onKindChanged() {
            if (popup.requestedOpen) {
                popup.place();
                popup.refreshCurrent();
            }
        }
        function onTargetChanged() {
            if (popup.requestedOpen)
                popup.place();
        }
    }

    HyprlandFocusGrab {
        windows: [popup]
        active: popup.requestedOpen && popup.visible && !PopupState.suppressGrab
        onCleared: PopupState.close()
    }

    Rectangle {
        id: popupSurface
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.border
        clip: true
        opacity: popup.requestedOpen ? 1 : 0

        Shortcut {
            sequence: "Esc"
            context: Qt.WindowShortcut
            autoRepeat: false
            enabled: popup.requestedOpen && !PopupState.suppressGrab
            onActivated: PopupState.close()
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }
        transform: Translate {
            y: popup.requestedOpen ? 0 : -8
            Behavior on y {
                NumberAnimation {
                    duration: Theme.animSlow
                    easing.type: Easing.OutCubic
                }
            }
        }

        Flickable {
            id: flick
            anchors.fill: parent
            anchors.margins: Theme.popupInset
            clip: true
            flickableDirection: Flickable.VerticalFlick
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: PopupState.kind === "tray" ? 0 : 10

                RowLayout {
                    Layout.fillWidth: true
                    visible: PopupState.kind !== "network" && PopupState.kind !== "bluetooth" && PopupState.kind !== "tray" && PopupState.kind !== "volume"

                    Text {
                        Layout.fillWidth: true
                        text: popup.title.toUpperCase()
                        color: Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.letterSpacing: 1.5
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: PopupState.kind !== "network" && PopupState.kind !== "bluetooth" && PopupState.kind !== "tray" && PopupState.kind !== "volume"
                    height: 1
                    color: Theme.border
                }

                Loader {
                    id: contentLoader
                    Layout.fillWidth: true
                    sourceComponent: popup.componentFor(PopupState.kind)
                    onLoaded: {
                        popup.refreshCurrent();
                        popup.place();
                    }
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 4
                visible: flick.contentHeight > flick.height && PopupState.kind !== "network" && PopupState.kind !== "tray"
                color: "transparent"

                Rectangle {
                    width: 3
                    x: 1
                    height: Math.max(24, flick.height * flick.visibleArea.heightRatio)
                    y: flick.visibleArea.yPosition * flick.height
                    radius: Theme.radiusSmall
                    color: Theme.border
                }
            }
        }
    }

    Component {
        id: networkComponent
        NetworkPopup {}
    }
    Component {
        id: bluetoothComponent
        BluetoothPopup {}
    }
    Component {
        id: audioComponent
        AudioPopup {}
    }
    Component {
        id: brightnessComponent
        BrightnessPopup {}
    }
    Component {
        id: batteryComponent
        BatteryPopup {}
    }
    Component {
        id: windowComponent
        WindowPopup {}
    }
    Component {
        id: trayComponent
        TrayPopup {
            popupWindow: popup
        }
    }
}
