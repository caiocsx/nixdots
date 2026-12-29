import Quickshell
import Quickshell.Services.Polkit
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components
import qs.modules.bar

PanelWindow {
    visible: agent.isActive && form.active
    implicitWidth: 400
    implicitHeight: form.implicitHeight + 2 * Theme.spacing.xxl
    color: Theme.background
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: BarState.popup.close()
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: Theme.border
    }

    Form {
        id: form

        anchors.fill: parent
        anchors.margins: Theme.spacing.xxl
        flow: agent.flow
    }

    component Form: ColumnLayout {
        id: root

        required property QtObject flow

        property bool retry: false
        readonly property bool active: !!flow && !flow.isCompleted && !flow.isCancelled
        readonly property bool needsResponse: active && flow.isResponseRequired

        spacing: Theme.spacing.xl

        onFlowChanged: {
            retry = false;
            resetInput();
        }

        onNeedsResponseChanged: resetInput()
        onVisibleChanged: resetInput()

        function resetInput(): void {
            response.clear();
            if (!visible || !active)
                return;
            if (needsResponse)
                response.focusInput();
            else
                cancel.forceActiveFocus();
        }

        function submit(): void {
            if (!needsResponse)
                return;
            retry = false;
            const value = response.text;
            response.clear();
            flow.submit(value);
        }

        function dismiss(): void {
            response.clear();
            if (active)
                flow.cancelAuthenticationRequest();
        }

        Connections {
            target: root.flow

            function onSelectedIdentityChanged(): void {
                root.retry = false;
                root.resetInput();
            }

            function onAuthenticationFailed(): void {
                root.retry = true;
                root.resetInput();
            }

            function onInputPromptChanged(): void {
                root.resetInput();
            }

            function onResponseVisibleChanged(): void {
                root.resetInput();
            }
        }

        Shortcut {
            enabled: root.active && root.visible
            context: Qt.WindowShortcut
            sequence: "Escape"
            autoRepeat: false

            onActivated: root.dismiss()
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.xl

            Rectangle {
                implicitWidth: 44
                implicitHeight: 44
                color: Theme.selected

                Icon {
                    anchors.centerIn: parent
                    text: Icons.lock
                    color: Theme.accent
                    font.pixelSize: Theme.font.xxxl
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacing.xs

                StyledText {
                    text: "AUTHENTICATION REQUIRED"
                    font.pixelSize: Theme.font.sm
                    font.bold: true
                    font.letterSpacing: 1
                    color: Theme.mix(Theme.accent, Theme.foreground, 0.35)
                }

                StyledText {
                    Layout.fillWidth: true
                    text: root.flow?.actionId ?? ""
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    font.pixelSize: Theme.font.sm
                    color: Theme.muted
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.border
        }

        StyledText {
            Layout.fillWidth: true
            text: root.flow?.message ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
        }

        ListView {
            id: identities

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, 120)
            visible: count > 0
            clip: true
            model: root.flow?.identities ?? []
            boundsBehavior: Flickable.StopAtBounds

            delegate: ListRow {
                required property QtObject modelData

                width: identities.width
                enabled: identities.count > 1
                opacity: 1
                active: root.flow?.selectedIdentity === modelData
                title: modelData.displayName || modelData.string
                subtitle: modelData.displayName && modelData.displayName !== modelData.string ? modelData.string : ""
                trailing: active ? Icons.check : ""

                onClicked: {
                    if (!active)
                        root.flow.selectedIdentity = modelData;
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.flow?.supplementaryMessage || (root.retry ? "Authentication failed. Try again." : "")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font.pixelSize: Theme.font.sm
            color: root.retry || root.flow?.supplementaryIsError ? Theme.mix(Theme.red, Theme.foreground, 0.55) : Theme.muted
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.needsResponse
            spacing: Theme.spacing.md

            StyledText {
                id: prompt

                Layout.fillWidth: true
                text: root.flow?.inputPrompt || "Response"
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: Theme.font.sm
                color: Theme.muted
            }

            PasswordInput {
                id: response

                Layout.fillWidth: true
                implicitHeight: 36
                accessibleName: prompt.text
                placeholder: ""
                responseVisible: root.flow?.responseVisible ?? false

                onAccepted: root.submit()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.lg

            ActionButton {
                id: cancel

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 36
                text: "Cancel"

                onClicked: root.dismiss()
            }

            ActionButton {
                id: authenticate

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 36
                enabled: root.needsResponse
                text: "Authenticate"

                onClicked: root.submit()

                background: Rectangle {
                    color: authenticate.down ? Theme.highlight : authenticate.hovered ? Theme.mix(Theme.selected, Theme.accent, 0.2) : Theme.selected
                    border.color: authenticate.visualFocus ? Theme.foreground : Theme.accent
                }
            }
        }
    }
}
