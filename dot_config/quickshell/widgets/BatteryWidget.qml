import QtQuick
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import "../common"

// Laptop and connected device batteries, driven by UPower and BlueZ signals (no polling).
Item {
    id: root
    required property var host

    readonly property var devices: {
        const out = [], seen = []
        for (const d of UPower.devices.values) {
            if (!d.isPresent || d.type === UPowerDeviceType.LinePower) continue
            const name = d.isLaptopBattery ? "This Laptop" : (d.model || "Device")
            seen.push(name)
            out.push({
                name: name,
                icon: d.isLaptopBattery ? "laptop" : d.type === UPowerDeviceType.Mouse ? "mouse" : d.type === UPowerDeviceType.Keyboard ? "keyboard"
                    : d.type === UPowerDeviceType.Phone ? "device-mobile" : d.type === UPowerDeviceType.Headset || d.type === UPowerDeviceType.Headphones ? "headphones" : "bluetooth",
                level: d.percentage <= 1 ? d.percentage : d.percentage / 100,
                charging: d.state === UPowerDeviceState.Charging
            })
        }
        for (const d of Bluetooth.devices.values) {
            const name = d.name || d.deviceName
            if (!d.connected || !d.batteryAvailable || seen.indexOf(name) >= 0) continue
            out.push({ name: name, icon: d.icon.startsWith("audio") ? "headphones" : d.icon === "input-mouse" ? "mouse" : d.icon === "input-keyboard" ? "keyboard" : "bluetooth", level: d.battery, charging: false })
        }
        return out.slice(0, 4)
    }

    // small with only one battery: one large ring says more than three empty ones
    readonly property bool solo: host.size === "s" && devices.length === 1

    Column {
        anchors.centerIn: parent
        visible: root.solo
        spacing: 8
        Ring {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 92; height: 92
            stroke: 8
            value: root.solo ? root.devices[0].level : 0
            color: root.solo && root.devices[0].level <= 0.2 && !root.devices[0].charging ? Theme.destructive : Theme.accent
            Icon { anchors.centerIn: parent; name: root.solo ? root.devices[0].icon : ""; size: 30; filled: true }
            Icon { anchors.horizontalCenter: parent.horizontalCenter; y: -5; visible: root.solo && root.devices[0].charging; name: "lightning"; size: 18; filled: true }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.solo ? Math.round(root.devices[0].level * 100) + "%" : ""
            font.pixelSize: 20
            font.features: ({ "tnum": 1 })
        }
    }

    Grid {
        visible: !root.solo
        anchors.centerIn: parent
        columns: root.host.size === "s" ? 2 : 4
        columnSpacing: root.host.size === "s" ? 10 : 12
        rowSpacing: 10
        Repeater {
            model: 4
            Column {
                id: slot
                required property int index
                readonly property var dev: root.devices[index] || null
                spacing: 8
                Ring {
                    width: 60; height: 60
                    stroke: 5
                    value: slot.dev ? slot.dev.level : 0
                    color: slot.dev && slot.dev.level <= 0.2 && !slot.dev.charging ? Theme.destructive : Theme.accent
                    Icon { anchors.centerIn: parent; visible: !!slot.dev; name: slot.dev ? slot.dev.icon : ""; size: 22; filled: true }
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; y: -6; visible: !!slot.dev && slot.dev.charging; name: "lightning"; size: 13; filled: true }
                }
                Label {
                    visible: root.host.size === "m"
                    width: 60
                    horizontalAlignment: Text.AlignHCenter
                    text: slot.dev ? Math.round(slot.dev.level * 100) + "%" : "–"
                    font.pixelSize: 17
                    color: slot.dev ? Theme.fg : Theme.fgFaint
                    font.features: ({ "tnum": 1 })
                }
            }
        }
    }
}
