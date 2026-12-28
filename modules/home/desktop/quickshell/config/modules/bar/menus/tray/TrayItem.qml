import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

MouseArea {
    id: root

    required property SystemTrayItem modelData

    signal menuRequested

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: modelData?.tooltipTitle || modelData?.title || modelData?.id || ""

    Accessible.onPressAction: activate(Qt.LeftButton)
    onClicked: mouse => activate(mouse.button)

    onWheel: wheel => {
        const delta = wheel.angleDelta;
        const horizontal = Math.abs(delta.x) > Math.abs(delta.y);
        modelData.scroll(horizontal ? delta.x : delta.y, horizontal);
    }

    Keys.onReturnPressed: activate(Qt.LeftButton)
    Keys.onSpacePressed: activate(Qt.LeftButton)
    Keys.onMenuPressed: activate(Qt.RightButton)

    function activate(button: int): void {
        if (!modelData)
            return;
        if (button === Qt.RightButton || modelData.onlyMenu) {
            if (modelData.hasMenu && modelData.menu)
                menuRequested();
        } else if (button === Qt.MiddleButton) {
            modelData.secondaryActivate();
        } else {
            modelData.activate();
        }
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: 14
        source: root.modelData?.icon ?? ""
        opacity: root.containsMouse || root.activeFocus ? 1 : 0.85
    }
}
