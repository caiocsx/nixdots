pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core
import qs.components

PopupWindow {
    id: root

    property Item trigger
    readonly property int padding: 5

    implicitWidth: 240
    implicitHeight: Math.min(420, pages.implicitHeight + 2 * padding)
    grabFocus: false
    visible: false
    color: "transparent"

    onTriggerChanged: {
        if (!trigger)
            visible = false;
    }

    onVisibleChanged: {
        if (!visible) {
            pages.clear();
            trigger = null;
        }
    }

    function openAt(item: Item, handle: QsMenuHandle): void {
        if (!anchor.window || !item || !handle)
            return;

        trigger = item;
        const gap = Theme.spacing.md;
        const point = item.mapToItem(null, 0, item.height);
        const maxX = Math.max(gap, anchor.window.width - implicitWidth - gap);
        anchor.rect.x = Math.round(Math.max(gap, Math.min(point.x, maxX)));
        anchor.rect.y = Math.round(point.y + gap);
        anchor.rect.width = item.width;
        anchor.rect.height = item.height;
        pages.clear();
        pages.push(pageComponent, {
            handle: handle
        });
        visible = true;
    }

    function back(): void {
        if (pages.depth <= 1) {
            visible = false;
            return;
        }
        pages.pop();
        if (pages.currentItem.returnTarget?.enabled)
            pages.currentItem.returnTarget.forceActiveFocus(Qt.BacktabFocusReason);
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.border
    }

    T.StackView {
        id: pages

        anchors.fill: parent
        anchors.margins: root.padding
        implicitHeight: currentItem?.implicitHeight ?? 0
        focus: true
    }

    Component {
        id: pageComponent

        ColumnLayout {
            id: page

            required property QsMenuHandle handle
            property string title
            property Item returnTarget

            spacing: 0

            Keys.onLeftPressed: root.back()
            Keys.onUpPressed: moveFocus(-1)
            Keys.onDownPressed: moveFocus(1)

            onHandleChanged: {
                if (!handle && pages.currentItem === page)
                    root.visible = false;
            }

            function moveFocus(step: int): void {
                const count = entries.count;
                let index = step > 0 ? -1 : 0;
                for (let i = 0; i < count; ++i) {
                    if (entries.itemAt(i)?.activeFocus) {
                        index = i;
                        break;
                    }
                }
                for (let i = 0; i < count; ++i) {
                    index = (index + step + count) % count;
                    const item = entries.itemAt(index);
                    if (item?.enabled) {
                        item.forceActiveFocus(Qt.TabFocusReason);
                        return;
                    }
                }
            }

            QsMenuOpener {
                id: opener

                menu: page.handle
            }

            ListRow {
                visible: page.title !== ""
                implicitHeight: 30
                horizontalPadding: Theme.spacing.lg
                verticalPadding: 0
                glyph: Icons.chevronLeft
                title: page.title
                Accessible.name: "Back from " + page.title

                onClicked: root.back()
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: Theme.spacing.sm
                Layout.bottomMargin: Theme.spacing.sm
                visible: page.title !== ""
                implicitHeight: 1
                color: Theme.border
            }

            Flickable {
                id: view

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 360)
                contentWidth: width
                contentHeight: column.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height
                clip: true

                Column {
                    id: column

                    width: view.width

                    Repeater {
                        id: entries

                        model: opener.children

                        TrayMenuRow {
                            width: column.width

                            onClicked: {
                                if (modelData.hasChildren) {
                                    page.returnTarget = this;
                                    pages.push(pageComponent, {
                                        handle: modelData,
                                        title: text
                                    });
                                } else {
                                    modelData.triggered();
                                    root.visible = false;
                                }
                            }

                            onActiveFocusChanged: {
                                if (!activeFocus)
                                    return;
                                if (y < view.contentY)
                                    view.contentY = y;
                                else if (y + height > view.contentY + view.height)
                                    view.contentY = y + height - view.height;
                            }
                        }
                    }
                }
            }
        }
    }
}
