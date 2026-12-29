import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import qs.core
import qs.services as Services
import qs.components
import qs.modules.bar.menus.components

Rectangle {
    id: root

    required property WifiNetwork network
    required property int connectionWidth
    required property bool inKnownSection
    required property bool selected

    readonly property bool pending: Services.Network.pending === network
    readonly property bool secure: Services.Network.secure(network)
    readonly property bool supported: !secure || Services.Network.supportsPassword(network)
    readonly property bool available: !Services.Network.busy && !network.stateChanging

    signal requested
    signal reveal

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + 2 * Theme.spacing.sm
    color: selected ? Theme.selected : networkButton.hovered || networkButton.activeFocus ? Theme.highlight : "transparent"

    onSelectedChanged: {
        if (selected)
            Qt.callLater(focusForm);
    }

    onPendingChanged: {
        if (selected && !pending && !network?.connected)
            Qt.callLater(focusForm);
    }

    Component.onCompleted: {
        if (selected)
            Qt.callLater(focusForm);
    }

    function focusForm(): void {
        if (!selected || pending)
            return;
        if (password.visible)
            password.focusInput();
        else if (confirm.visible)
            confirm.forceActiveFocus();
        else
            cancel.forceActiveFocus();
        reveal();
    }

    function submit(): void {
        if (!available || !supported || (secure && !password.text))
            return;
        Services.Network.join(network, password.text);
        password.clear();
    }

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.md

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.md

            T.Button {
                id: networkButton

                Layout.fillWidth: true
                implicitHeight: Math.max(28, contentItem.implicitHeight)
                leftPadding: Theme.spacing.xs
                rightPadding: Theme.spacing.lg
                hoverEnabled: !root.inKnownSection
                enabled: root.available && !root.inKnownSection
                Accessible.name: root.network.name

                onClicked: root.requested()

                onActiveFocusChanged: {
                    if (activeFocus)
                        root.reveal();
                }

                contentItem: RowLayout {
                    spacing: Theme.spacing.xl

                    Icon {
                        text: Icons.wifiIcon(root.network.signalStrength)
                        color: root.network.connected ? Theme.accent : Theme.muted
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacing.xs

                        StyledText {
                            Layout.fillWidth: true
                            text: root.network.name
                            textFormat: Text.PlainText
                            font.pixelSize: Theme.font.sm
                            elide: Text.ElideRight
                        }

                        StyledText {
                            visible: root.network.connected || root.pending
                            text: root.pending ? Services.Network.progress : "Connected"
                            font.pixelSize: Theme.font.xs
                            color: Theme.accent
                        }
                    }

                    Icon {
                        visible: root.secure
                        text: Icons.lock
                        color: Theme.muted
                        font.pixelSize: Theme.font.sm
                    }
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
            }

            ActionButton {
                Layout.minimumWidth: root.connectionWidth + 2 * horizontalPadding
                visible: root.inKnownSection
                enabled: root.available
                text: root.network.connected ? "Disconnect" : "Connect"
                Accessible.name: text + " " + root.network.name

                onClicked: Services.Network.toggleConnection(root.network)

                onActiveFocusChanged: {
                    if (activeFocus)
                        root.reveal();
                }
            }

            ActionButton {
                visible: root.inKnownSection && root.network.known
                enabled: root.available
                glyph: Icons.trash
                Accessible.name: "Forget " + root.network.name

                onClicked: Services.Network.forget(root.network)

                onActiveFocusChanged: {
                    if (activeFocus)
                        root.reveal();
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Theme.spacing.sm
            Layout.rightMargin: Theme.spacing.sm
            visible: root.selected && !root.pending
            spacing: Theme.spacing.sm

            PasswordInput {
                id: password

                Layout.fillWidth: true
                accessibleName: "Wi-Fi password"
                allowReveal: true
                visible: root.secure && root.supported
                enabled: root.available

                onAccepted: root.submit()
            }

            StyledText {
                Layout.fillWidth: true
                visible: !password.visible
                text: root.supported ? "Open network" : "Configure this network in NetworkManager."
                font.pixelSize: Theme.font.sm
                wrapMode: Text.Wrap
            }

            ActionButton {
                id: confirm

                visible: root.supported
                enabled: root.available && (!root.secure || password.text.length > 0)
                glyph: Icons.check
                Accessible.name: "Connect to " + root.network.name

                onClicked: root.submit()
            }

            ActionButton {
                id: cancel

                glyph: Icons.close
                Accessible.name: "Cancel"

                onClicked: root.requested()
            }
        }

        StatusLine {
            Layout.leftMargin: Theme.spacing.sm
            visible: password.visible && Services.Network.passwordErrorNetwork === root.network
            status: ""
            error: Services.Network.error

            onVisibleChanged: {
                if (visible)
                    Qt.callLater(root.reveal);
            }
        }
    }
}
