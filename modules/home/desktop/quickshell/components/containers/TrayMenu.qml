import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.config

PopupWindow {
    id: root

    property var anchorWindow: null
    property var anchorItem: null
    property var menuHandle: null
    property real anchorX: 0
    property real anchorY: 0
    property real anchorWidth: 1
    property real anchorHeight: 1

    property var _stack: []
    readonly property int _depth: _stack.length
    readonly property var _current: _depth > 0 ? _stack[_depth - 1] : null

    function openAt(item, window, handle) {
        if (!window || !handle || !item)
            return;
        anchorWindow = window;
        anchorItem = item;
        menuHandle = handle;
        _resetStack();

        const point = item.mapToItem(null, 0, item.height);
        const maxX = Math.max(Theme.popupGap, window.width - implicitWidth - Theme.popupGap);
        anchorX = Math.round(Math.max(Theme.popupGap, Math.min(point.x, maxX)));
        anchorY = Math.round(point.y + Theme.popupGap);
        anchorWidth = Math.max(1, item.width);
        anchorHeight = Math.max(1, item.height);

        visible = true;
        grab.active = true;
    }

    function closeMenu() {
        grab.active = false;
        visible = false;
    }

    function _resetStack() {
        for (let i = _stack.length - 1; i >= 0; i--) {
            const entry = _stack[i];
            if (entry && entry.opener)
                entry.opener.destroy();
        }
        _stack = [];
        listFlick.contentY = 0;
    }

    function _pushSubmenu(entry, title) {
        const opener = openerComponent.createObject(root, {
            menu: entry
        });
        if (!opener)
            return;
        const next = _stack.slice();
        next.push({
            opener: opener,
            title: title || ""
        });
        _stack = next;
        listFlick.contentY = 0;
    }

    function _popSubmenu() {
        if (_stack.length === 0)
            return;
        const next = _stack.slice();
        const top = next.pop();
        _stack = next;
        if (top && top.opener)
            top.opener.destroy();
        listFlick.contentY = 0;
    }

    anchor.window: anchorWindow
    anchor.rect.x: anchorX
    anchor.rect.y: anchorY
    anchor.rect.width: anchorWidth
    anchor.rect.height: anchorHeight

    visible: false
    color: "transparent"
    implicitWidth: 240
    implicitHeight: Math.min(420, content.implicitHeight)

    onVisibleChanged: {
        if (!visible) {
            grab.active = false;
            _resetStack();
            menuHandle = null;
        }
    }

    HyprlandFocusGrab {
        id: grab
        windows: [root]
        active: false
        onCleared: root.closeMenu()
    }

    Component {
        id: openerComponent
        QsMenuOpener {}
    }

    QsMenuOpener {
        id: rootOpener
        menu: root.menuHandle
    }

    readonly property var _entries: _current ? _current.opener.children : (rootOpener.children || [])
    readonly property string _title: _current ? _current.title : ""

    Rectangle {
        id: content
        anchors.fill: parent
        color: Theme.bg
        border.width: 1
        border.color: Theme.border
        radius: 0
        implicitWidth: 240
        implicitHeight: layout.implicitHeight + 10

        Shortcut {
            sequence: "Esc"
            context: Qt.WindowShortcut
            autoRepeat: false
            enabled: root.visible
            onActivated: root._depth > 0 ? root._popSubmenu() : root.closeMenu()
        }

        ColumnLayout {
            id: layout
            anchors.fill: parent
            anchors.margins: 5
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                visible: root._depth > 0
                implicitHeight: 30
                radius: 0
                color: backMouse.containsMouse ? Theme.surface : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        text: "‹"
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root._title
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root._popSubmenu()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: root._depth > 0
                implicitHeight: 1
                color: Theme.border
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            Flickable {
                id: listFlick
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(360, listColumn.implicitHeight)
                contentWidth: width
                contentHeight: listColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height

                Column {
                    id: listColumn
                    width: listFlick.width
                    spacing: 0

                    Repeater {
                        model: root._entries

                        delegate: Rectangle {
                            id: row
                            required property var modelData

                            readonly property bool isSep: !!modelData.isSeparator
                            readonly property bool hasKids: !!modelData.hasChildren
                            readonly property bool isEnabled: modelData.enabled !== false
                            readonly property string label: String(modelData.text || "")
                            readonly property bool checked: modelData.checkState === Qt.Checked
                            readonly property string iconSource: String(modelData.icon || "")

                            width: listColumn.width
                            implicitHeight: isSep ? 9 : 30
                            radius: 0
                            color: !isSep && rowMouse.containsMouse && isEnabled ? Theme.surface : "transparent"
                            opacity: isEnabled ? 1 : 0.45

                            Rectangle {
                                visible: row.isSep
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                height: 1
                                color: Theme.border
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 8
                                visible: !row.isSep

                                Text {
                                    Layout.preferredWidth: 14
                                    horizontalAlignment: Text.AlignHCenter
                                    text: row.checked ? "✓" : ""
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 2
                                }

                                IconImage {
                                    visible: row.iconSource !== ""
                                    Layout.preferredWidth: 16
                                    Layout.preferredHeight: 16
                                    source: row.iconSource
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: row.label
                                    color: Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize - 1
                                    elide: Text.ElideRight
                                }

                                Text {
                                    visible: row.hasKids
                                    text: "›"
                                    color: Theme.subtext
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: !row.isSep && row.isEnabled
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (row.hasKids)
                                        root._pushSubmenu(row.modelData, row.label);
                                    else {
                                        row.modelData.triggered();
                                        root.closeMenu();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
