pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.styles

Singleton {
    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device?.ready && device?.isLaptopBattery ? true : false
    readonly property real level: available ? device.percentage : 0   // 0..1
    readonly property bool charging: available && (device.state === UPowerDeviceState.Charging || device.state === UPowerDeviceState.FullyCharged)
    readonly property string icon: charging ? Icons.charging : Icons.battery
    readonly property string status: {
        if (!available) return "";
        if (device.state === UPowerDeviceState.FullyCharged) return "Fully charged";
        const s = charging ? device.timeToFull : device.timeToEmpty;
        const t = s > 0 ? Math.floor(s / 3600) + "h " + Math.floor(s % 3600 / 60) + "m" : "";
        return charging ? (t ? t + " to full" : "Charging") : (t ? t + " left" : "On battery");
    }
}
