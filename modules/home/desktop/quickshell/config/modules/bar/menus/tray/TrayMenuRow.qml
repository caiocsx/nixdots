import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core
import qs.components

T.ItemDelegate {
    id: root

    required property QsMenuEntry modelData
    readonly property bool separator: modelData.isSeparator
    readonly property bool marked: modelData.checkState === Qt.Checked

    horizontalPadding: separator ? Theme.spacing.md : Theme.spacing.lg
    implicitHeight: separator ? 9 : 30
    enabled: !separator && modelData.enabled
    hoverEnabled: enabled
    opacity: separator || enabled ? 1 : 0.45
    text: modelData.text
    Accessible.ignored: separator
    Accessible.checkable: modelData.buttonType !== QsMenuButtonType.None
    Accessible.checked: marked

    Keys.onReturnPressed: click()

    Keys.onRightPressed: {
        if (modelData.hasChildren)
            click();
    }

    background: Rectangle {
        color: {
            if (!root.enabled)
                return "transparent";
            if (root.down)
                return Theme.selected;
            return root.hovered || root.visualFocus ? Theme.surface : "transparent";
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.separator
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 2 * Theme.spacing.md
            height: 1
            color: Theme.border
        }
    }

    contentItem: RowLayout {
        visible: !root.separator
        spacing: Theme.spacing.lg

        Icon {
            Layout.preferredWidth: 14
            text: root.marked ? Icons.check : ""
            font.pixelSize: Theme.font.sm
        }

        IconImage {
            visible: root.modelData.icon !== ""
            implicitSize: 16
            source: root.modelData.icon
        }

        StyledText {
            Layout.fillWidth: true
            text: root.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
        }

        Icon {
            visible: root.modelData.hasChildren
            text: Icons.chevronRight
            color: Theme.muted
        }
    }

    HoverHandler {
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
    }
}
