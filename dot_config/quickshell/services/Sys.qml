pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower

// Network, Bluetooth and battery in one place, as plain icon names and labels.
Singleton {
    id: root

    // ---- network ----
    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property var wifiDevice: {
        for (const d of Networking.devices.values) if (d.type === DeviceType.Wifi) return d
        return null
    }
    readonly property var wiredDevice: {
        for (const d of Networking.devices.values) if (d.type === DeviceType.Wired) return d
        return null
    }
    readonly property var activeNetwork: {
        if (!wifiDevice) return null
        for (const n of wifiDevice.networks.values) if (n.connected) return n
        return null
    }
    readonly property bool wiredUp: wiredDevice ? wiredDevice.connected : false
    readonly property bool hasWifi: wifiDevice !== null

    readonly property string netIcon: {
        if (wifiOn && activeNetwork) {
            const s = activeNetwork.signalStrength
            const q = s > 0.8 ? "excellent" : s > 0.55 ? "good" : s > 0.3 ? "ok" : s > 0.1 ? "weak" : "none"
            return "status/network-wireless-signal-" + q + "-symbolic"
        }
        if (wiredUp) return "status/network-wired-symbolic"
        if (!wifiOn) return "status/network-wireless-disabled-symbolic"
        return "status/network-wireless-offline-symbolic"
    }
    readonly property string netLabel: {
        if (wifiOn && activeNetwork) return activeNetwork.name
        if (wiredUp) return "Ethernet"
        return wifiOn ? "Not Connected" : "Off"
    }
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled }

    // ---- bluetooth ----
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btPresent: btAdapter !== null
    readonly property bool btOn: btAdapter ? btAdapter.enabled : false
    readonly property var btConnected: {
        const out = []
        if (btAdapter) for (const d of btAdapter.devices.values) if (d.connected) out.push(d)
        return out
    }
    readonly property string btIcon: !btOn ? "status/bluetooth-disabled-symbolic"
        : btConnected.length > 0 ? "status/bluetooth-active-symbolic" : "devices/bluetooth-symbolic"
    readonly property string btLabel: !btOn ? "Off"
        : btConnected.length === 0 ? "On"
        : btConnected.length === 1 ? (btConnected[0].name || btConnected[0].deviceName) : btConnected.length + " Devices"
    function toggleBluetooth() { if (btAdapter) btAdapter.enabled = !btAdapter.enabled }

    // ---- battery ----
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && battery.isPresent
    readonly property real batteryPercent: battery ? (battery.percentage <= 1.0 ? battery.percentage * 100 : battery.percentage) : 0
    readonly property bool charging: battery ? battery.state === UPowerDeviceState.Charging : false
    readonly property bool full: battery ? battery.state === UPowerDeviceState.FullyCharged : false
    readonly property string batteryIcon: {
        const lvl = Math.max(0, Math.min(100, Math.round(batteryPercent / 10) * 10))
        if (full) return "status/battery-level-100-charged-symbolic"
        return "status/battery-level-" + lvl + (charging ? "-charging" : "") + "-symbolic"
    }
    readonly property string batteryLabel: {
        if (!hasBattery) return ""
        const pct = Math.round(batteryPercent) + "%"
        const secs = charging ? battery.timeToFull : battery.timeToEmpty
        let t = ""
        if (secs > 0) { const h = Math.floor(secs / 3600), m = Math.round((secs % 3600) / 60); t = (h > 0 ? h + " h " : "") + m + " min" }
        return pct + (full ? " · Charged" : charging ? " · Charging" + (t ? ", " + t + " to full" : "") : (t ? " · " + t + " left" : ""))
    }
}
