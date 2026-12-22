pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import qs.config

Singleton {
    readonly property var device: UPower.displayDevice
    readonly property bool available: Config.batteryAvailable && !!device?.ready && device.isPresent
    readonly property int percent: available ? Math.round(device.percentage * 100) : 0
    readonly property real watts: available ? Math.abs(device.changeRate) : 0
    readonly property bool charging: available && device.state === UPowerDeviceState.Charging
    readonly property string status: {
        if (!available)
            return "";
        switch (device.state) {
        case UPowerDeviceState.Charging:
            return "Charging";
        case UPowerDeviceState.Discharging:
            return "Discharging";
        case UPowerDeviceState.FullyCharged:
            return "Full";
        case UPowerDeviceState.Empty:
            return "Empty";
        default:
            return "Not charging";
        }
    }
    readonly property string timeLeft: {
        if (!available)
            return "";
        const seconds = charging ? device.timeToFull : device.timeToEmpty;
        if (!(seconds > 0))
            return "";
        const minutes = Math.ceil(seconds / 60);
        return minutes < 60 ? minutes + " min" : Math.floor(minutes / 60) + " h " + minutes % 60 + " min";
    }
}
