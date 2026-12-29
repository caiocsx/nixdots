import Quickshell
import QtQuick
import qs.core
import qs.modules.dialogs

ShellRoot {
    component Request: QtObject {
        property string message: "Authentication is required to change system settings."
        property string actionId: "org.example.settings.change"
        property list<QtObject> identities: [
            QtObject { property string displayName: "Administrator"; property string string: "admin" },
            QtObject { property string displayName: "Operator"; property string string: "operator" }
        ]
        property QtObject selectedIdentity: identities[0]
        property bool isResponseRequired: true
        property bool isCompleted: false
        property bool isCancelled: false
        property bool responseVisible: false
        property string inputPrompt: "Password:"
        property string supplementaryMessage: ""
        property bool supplementaryIsError: false
        property int submissions: 0

        signal authenticationFailed

        function submit(value: string): void {
            if (isResponseRequired && value === "dummy")
                submissions++;
            isResponseRequired = false;
        }

        function cancelAuthenticationRequest(): void {
            isCancelled = true;
        }
    }

    Request { id: first }
    Request { id: second }
    Request { id: third }

    Window {
        id: window

        visible: true
        width: 400
        height: form.implicitHeight + 32
        color: Theme.background

        Polkit.Form {
            id: form

            anchors.fill: parent
            anchors.margins: 16
            flow: first
        }
    }

    Timer {
        interval: 250
        running: true

        function check(ok: bool, label: string): void {
            if (!ok)
                throw new Error(label);
        }

        onTriggered: {
            const input = window.activeFocusItem;
            check(input instanceof TextInput && input.echoMode === TextInput.Password, "initial focus and masking");
            const cancel = input.nextItemInFocusChain(true);
            check(cancel.text === "Cancel", "Tab from response to cancel");
            check(cancel.nextItemInFocusChain(false) === input, "Shift+Tab back to response");
            const previous = input.nextItemInFocusChain(false);
            check(previous !== input && previous.nextItemInFocusChain(true) === input, "Tab into response");
            input.text = "dummy";
            first.selectedIdentity = first.identities[1];
            check(!input.length, "identity change");
            input.text = "dummy";
            input.accepted();
            form.submit();
            check(first.submissions === 1 && !input.length, "single submission");
            first.authenticationFailed();
            first.isResponseRequired = true;
            check(input.activeFocus && form.retry, "retry");
            input.text = "dummy";
            first.responseVisible = true;
            check(!input.length && input.echoMode === TextInput.Normal, "response visibility");
            input.text = "dummy";
            first.inputPrompt = "Next response:";
            check(!input.length, "multi-step prompt");
            input.text = "dummy";
            form.flow = second;
            check(!form.retry && !input.length && input.echoMode === TextInput.Password, "queued request");
            input.text = "dummy";
            form.dismiss();
            check(second.isCancelled && !input.length, "user cancellation");
            first.responseVisible = false;
            form.flow = first;
            input.text = "dummy";
            first.isCancelled = true;
            check(!input.length, "daemon cancellation");
            form.flow = third;
            input.text = "dummy";
            third.isCompleted = true;
            check(!form.active && !input.length, "completed request");
            form.flow = null;
            check(!form.active, "idle");
            console.log("Polkit form tests passed");
            Qt.quit();
        }
    }
}
