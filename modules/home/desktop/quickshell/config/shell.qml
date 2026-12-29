import Quickshell
import qs.modules.bar
import qs.modules.dialogs

ShellRoot {
    BluetoothPairing {}
    Polkit {}

    Variants {
        model: Quickshell.screens

        Bar {
            required property ShellScreen modelData

            screen: modelData
        }
    }
}
