pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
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

    readonly property string netGlyph: {
        if (wifiOn && activeNetwork) {
            const s = activeNetwork.signalStrength
            return s > 0.66 ? "wifi-high" : s > 0.33 ? "wifi-medium" : s > 0.1 ? "wifi-low" : "wifi-none"
        }
        if (wiredUp) return "plugs-connected"
        if (!wifiOn) return "wifi-slash"
        return "wifi-x"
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
    readonly property string btGlyph: !btOn ? "bluetooth-slash" : btConnected.length > 0 ? "bluetooth-connected" : "bluetooth"
    readonly property string btLabel: !btOn ? "Off"
        : btConnected.length === 0 ? "On"
        : btConnected.length === 1 ? (btConnected[0].name || btConnected[0].deviceName) : btConnected.length + " Devices"
    function toggleBluetooth() { if (btAdapter) btAdapter.enabled = !btAdapter.enabled }

    // ---- battery ----
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && battery.isPresent
    readonly property real batteryPercent: battery ? (battery.percentage <= 1.0 ? battery.percentage * 100 : battery.percentage) : 0
    readonly property bool batteryReady: hasBattery && battery.ready && batteryPercent > 0
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property int level: Math.round(batteryPercent)
    readonly property bool charging: battery ? battery.state === UPowerDeviceState.Charging : false
    readonly property bool full: battery ? battery.state === UPowerDeviceState.FullyCharged : false
    readonly property string batteryGlyph: {
        if (charging) return "battery-charging"
        const p = batteryPercent
        return p > 85 ? "battery-full" : p > 60 ? "battery-high" : p > 35 ? "battery-medium" : p > 12 ? "battery-low" : "battery-empty"
    }
    readonly property string batteryLabel: {
        if (!hasBattery) return ""
        const pct = Math.round(batteryPercent) + "%"
        const secs = charging ? battery.timeToFull : battery.timeToEmpty
        let t = ""
        if (secs > 0) { const h = Math.floor(secs / 3600), m = Math.round((secs % 3600) / 60); t = (h > 0 ? h + " h " : "") + m + " min" }
        return pct + (full ? " · Charged" : charging ? " · Charging" + (t ? ", " + t + " to full" : "") : pluggedIn ? " · Plugged in" : (t ? " · " + t + " left" : ""))
    }
    readonly property string batteryDetail: {
        if (!hasBattery) return ""
        const secs = charging ? battery.timeToFull : battery.timeToEmpty
        let t = ""
        if (secs > 0) { const h = Math.floor(secs / 3600), m = Math.round((secs % 3600) / 60); t = (h > 0 ? h + " h " : "") + m + " min" }
        return full ? "Fully charged" : charging ? (t ? t + " until full" : "Charging") : pluggedIn ? "Plugged in, not charging" : (t ? t + " remaining" : "On battery")
    }

    // ---- battery packs & alerts ----
    property var packs: []
    readonly property bool limitSupported: packs.some(p => p.limitSupported)
    readonly property bool limitOn: limitSupported && packs.every(p => !p.limitSupported || p.limitOn)

    function refreshPacks() { packsP.running = true }
    function setChargeLimit(on) {
        const paths = packs.filter(p => p.limitSupported).map(p => p.path)
        if (paths.length === 0) return
        limitP.command = ["sh", "-c", 'val="$1"; shift; for p in "$@"; do busctl --system call org.freedesktop.UPower "$p" org.freedesktop.UPower.Device EnableChargeThreshold b "$val"; done', "sh", on ? "true" : "false", ...paths]
        limitP.running = true
    }

    // The Settings app loads these services too; only the shell may warn, suspend or switch power mode.
    readonly property bool watchdog: String(Quickshell.shellDir).indexOf("/hypr-settings/") < 0
    property int warned: 100
    property int warnId: 0

    function dismissWarn() {
        if (warnId <= 0) return
        Quickshell.execDetached(["busctl", "--user", "call", "org.freedesktop.Notifications", "/org/freedesktop/Notifications", "org.freedesktop.Notifications", "CloseNotification", "u", String(warnId)])
        warnId = 0
    }

    function checkBattery() {
        if (!watchdog) return
        if (pluggedIn) {
            warned = 100
            suspendTimer.stop()
            dismissWarn()
            return
        }
        if (!batteryReady) return
        const t = level <= 3 ? 3 : level <= 5 ? 5 : level <= 10 ? 10 : level <= 20 ? 20 : 100
        if (t < warned) {
            warned = t
            dismissWarn()
            const urg = t <= 5 ? "critical" : "normal"
            const title = t === 20 ? "Battery low"
                : t === 10 ? "Battery at " + level + "%"
                : t === 5 ? "Battery critically low"
                : "Sleeping in 30 seconds"
            const body = t === 20 ? level + "% left. Switching to Power Saver."
                : t === 10 ? "Plug in your charger soon."
                : t === 5 ? level + "% left. Plug in now."
                : "Plug in the charger to keep working."
            notifyP.command = ["notify-send", "-p", "-a", "Battery", "-i", "battery-caution", "-u", urg, "-t", "10000", title, body]
            notifyP.running = true
            if (t === 3) suspendTimer.restart()
        }
    }

    onBatteryReadyChanged: checkBattery()
    onLevelChanged: checkBattery()
    onPluggedInChanged: checkBattery()

    Component.onCompleted: refreshPacks()

    Timer {
        id: suspendTimer
        interval: 30000
        repeat: false
        onTriggered: if (!root.pluggedIn && root.level <= 3) Quickshell.execDetached(["systemctl", "suspend"])
    }

    Process {
        id: packsP
        command: ["sh", "-c", 'for p in $(busctl --system --json=short call org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower EnumerateDevices 2>/dev/null | grep -oE \'/org/freedesktop/UPower/devices/battery_[A-Za-z0-9_]*\'); do printf \'%s\\t%s\\n\' "$p" "$(busctl --system --json=short call org.freedesktop.UPower "$p" org.freedesktop.DBus.Properties GetAll s org.freedesktop.UPower.Device 2>/dev/null)"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.split("\n")) {
                    const tab = line.indexOf("\t")
                    if (tab < 0) continue
                    const path = line.slice(0, tab)
                    try {
                        const d = JSON.parse(line.slice(tab + 1)).data[0]
                        const g = (k, def) => (d[k] && d[k].data !== undefined) ? d[k].data : def
                        if (!d || g("Type", 0) !== 2 || g("PowerSupply", false) !== true || g("IsPresent", false) !== true) continue
                        out.push({
                            path: path,
                            name: g("NativePath", ""),
                            health: Math.round(g("Capacity", 0)),
                            cycles: g("ChargeCycles", 0),
                            limitSupported: !!g("ChargeThresholdSupported", false),
                            limitOn: !!g("ChargeThresholdEnabled", false)
                        })
                    } catch (e) {}
                }
                root.packs = out
            }
        }
    }
    Process { id: limitP; onExited: root.refreshPacks() }
    Process {
        id: notifyP
        stdout: StdioCollector {
            onStreamFinished: {
                const id = parseInt(text.trim(), 10)
                if (id > 0) root.warnId = id
            }
        }
    }
}
