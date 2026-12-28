import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services as Services
import qs.components
import qs.modules.bar

PanelWindow {
    id: root

    readonly property Services.BluetoothAgent agent: Services.BluetoothAgent
    readonly property bool authorization: agent.kind === "AuthorizeService"
    readonly property string code: agent.request?.code ?? ""
    readonly property bool passkey: agent.kind === "RequestPasskey"
    readonly property bool needsInput: passkey || agent.kind === "RequestPinCode"
    readonly property string prompt: {
        switch (agent.kind) {
        case "RequestPinCode":
            return "Enter the device PIN.";
        case "RequestPasskey":
            return "Enter the passkey shown on the device.";
        case "DisplayPinCode":
        case "DisplayPasskey":
            return "Type this code on the device.";
        case "RequestConfirmation":
            return "Do both devices show this code?";
        case "AuthorizeService":
            return "Allow access to this service?";
        default:
            return "Allow this device to pair?";
        }
    }

    visible: agent.request !== null
    implicitWidth: 360
    implicitHeight: content.implicitHeight + 2 * Theme.spacing.xxl
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onVisibleChanged: {
        if (visible)
            BarState.popup.close();
    }

    Connections {
        target: root.agent

        function onRequestChanged(): void {
            input.clear();
            trust.checked = false;
            if (root.agent.request) {
                if (root.needsInput)
                    input.forceActiveFocus();
                else
                    reject.forceActiveFocus();
            }
        }
    }

    Shortcut {
        enabled: root.visible
        context: Qt.WindowShortcut
        sequence: "Escape"

        onActivated: root.agent.respond(false, "")
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.border
    }

    ColumnLayout {
        id: content

        anchors.centerIn: parent
        width: root.implicitWidth - 2 * Theme.spacing.xxl
        spacing: Theme.spacing.xl

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing.xl

            Rectangle {
                implicitWidth: 44
                implicitHeight: 44
                color: Theme.selected

                Icon {
                    anchors.centerIn: parent
                    text: Icons.bluetooth
                    color: Theme.accent
                    font.pixelSize: Theme.font.xxxl
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacing.xs

                StyledText {
                    text: root.authorization ? "BLUETOOTH ACCESS" : "BLUETOOTH PAIRING"
                    font.pixelSize: Theme.font.sm
                    font.letterSpacing: 1
                    font.bold: true
                    color: Theme.mix(Theme.accent, Theme.foreground, 0.35)
                }

                StyledText {
                    Layout.fillWidth: true
                    text: root.agent.device?.name || root.agent.address
                    textFormat: Text.PlainText
                    font.pixelSize: Theme.font.lg
                    font.bold: true
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                StyledText {
                    visible: !!root.agent.device?.name && root.agent.device.name !== text
                    text: root.agent.address
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.pixelSize: Theme.font.sm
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
            text: root.prompt
            wrapMode: Text.Wrap
        }

        Rectangle {
            Layout.fillWidth: true
            visible: root.code !== "" || root.agent.serviceName !== ""
            implicitHeight: details.implicitHeight + 2 * Theme.spacing.xl
            color: Theme.surface

            ColumnLayout {
                id: details

                anchors.centerIn: parent
                width: parent.width - 2 * Theme.spacing.xl
                spacing: Theme.spacing.sm

                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.agent.serviceName
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    font.bold: true
                    wrapMode: Text.WrapAnywhere
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: root.code !== ""
                    text: root.code
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: Theme.font.xxxl
                    font.letterSpacing: text.length <= 6 ? Theme.spacing.sm : 0
                    font.bold: true
                    wrapMode: Text.WrapAnywhere
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    visible: root.agent.kind === "DisplayPasskey"
                    text: (root.agent.request?.entered ?? 0) + " of 6 digits entered"
                    color: Theme.muted
                    font.pixelSize: Theme.font.sm
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            visible: root.needsInput
            implicitHeight: 40
            color: Theme.surface
            border.color: input.activeFocus ? Theme.accent : Theme.border

            TextInput {
                id: input

                anchors.fill: parent
                anchors.margins: Theme.spacing.md
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                font.letterSpacing: Theme.spacing.xs
                font.family: Theme.font.family
                font.pixelSize: Theme.font.md
                color: Theme.foreground
                echoMode: TextInput.Password
                maximumLength: root.passkey ? 6 : 16

                validator: RegularExpressionValidator {
                    regularExpression: root.passkey ? /[0-9]{1,6}/ : /[A-Za-z0-9]{1,16}/
                }

                Accessible.name: root.prompt

                onAccepted: {
                    if (acceptableInput)
                        root.agent.confirm(text, trust.checked);
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.agent.canTrust
            spacing: Theme.spacing.lg

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacing.xs

                StyledText {
                    text: "Trust this device"
                    font.bold: true
                }

                StyledText {
                    Layout.fillWidth: true
                    text: "Always allow all services."
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.font.sm
                    color: Theme.muted
                }
            }

            Toggle {
                id: trust

                Accessible.name: "Trust this device for all services"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacing.sm
            spacing: Theme.spacing.lg

            ActionButton {
                id: reject

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 36
                text: root.agent.displayOnly ? "Cancel" : "Reject"

                onClicked: root.agent.respond(false, "")
            }

            ActionButton {
                id: accept

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 36
                visible: !root.agent.displayOnly
                enabled: !root.needsInput || input.acceptableInput
                text: {
                    if (root.authorization)
                        return "Allow";
                    if (root.needsInput)
                        return "Submit";
                    return root.agent.kind === "RequestConfirmation" ? "Codes match" : "Pair";
                }

                background: Rectangle {
                    color: accept.down ? Theme.highlight : accept.hovered ? Theme.mix(Theme.selected, Theme.accent, 0.2) : Theme.selected
                    border.color: accept.visualFocus ? Theme.foreground : Theme.accent
                }

                onClicked: root.agent.confirm(input.text, trust.checked)
            }
        }
    }
}
