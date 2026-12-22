import QtQuick
import Quickshell
import "../common"
import "../services"

// The right side of the menu bar. Which items show, and in what order, comes from the Settings app (Theme.bar).
// Wi-Fi, Bluetooth and sound open Control Center on their page; battery has its own popover.
Row {
    id: root
    spacing: 0

    readonly property var all: ["tray", "spotlight", "wifi", "bluetooth", "sound", "keepawake", "battery", "control", "clock"]
    readonly property var items: {
        const saved = (Theme.bar.order || []).filter(id => all.indexOf(id) >= 0)
        const hidden = Theme.bar.hidden || []
        return saved.concat(all.filter(id => saved.indexOf(id) < 0)).filter(id => hidden.indexOf(id) < 0)
    }
    function present(id) {
        if (id === "bluetooth") return Sys.btPresent && Sys.btOn
        if (id === "keepawake") return KeepAwake.on
        if (id === "battery") return Sys.hasBattery
        return true
    }

    Repeater {
        model: root.items
        delegate: Loader {
            required property string modelData
            active: root.present(modelData)
            visible: active
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            sourceComponent: ({ tray: tray, spotlight: spotlight, wifi: wifi, bluetooth: bluetooth, sound: sound, keepawake: keepawake, battery: battery, control: control, clock: clock })[modelData]
        }
    }

    Component { id: tray; TrayArea {} }
    Component {
        id: spotlight
        BarButton {
            padding: 7
            onClicked: { Ui.close(); Quickshell.execDetached(["vicinae", "toggle"]) }
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "magnifying-glass"; size: 16; bold: true }
        }
    }
    Component { id: wifi; StatusGlyph { page: "wifi"; glyph: Sys.netGlyph; dimmed: !Sys.wifiOn && !Sys.wiredUp } }
    Component { id: bluetooth; StatusGlyph { page: "bluetooth"; glyph: Sys.btConnected.length > 0 ? "bluetooth-connected" : "bluetooth" } }
    Component { id: sound; StatusGlyph { page: "sound"; glyph: Audio.glyph; dimmed: Audio.muted } }
    Component {
        id: keepawake
        BarButton {
            padding: 6
            onClicked: KeepAwake.toggle()
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "coffee"; size: 16; bold: true }
        }
    }
    Component {
        id: battery
        BarButton {
            padding: 7
            active: Ui.open === "battery"
            onClicked: Ui.toggleBattery()
            Component.onCompleted: Ui.batteryButton = this
            Row {
                height: parent.height
                spacing: 5
                Label {
                    visible: Theme.bar.batteryPercent !== false
                    anchors.verticalCenter: parent.verticalCenter
                    height: parent.height
                    text: Math.round(Sys.batteryPercent) + "%"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    font.features: ({ "tnum": 1 })
                    color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
                }
                BatteryGlyph {
                    anchors.verticalCenter: parent.verticalCenter
                    percent: Sys.batteryPercent
                    charging: Sys.charging
                    color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
                }
            }
        }
    }
    Component {
        id: control
        BarButton {
            padding: 7
            active: Ui.open === "control" && Ui.ccPage === ""
            onClicked: Ui.showControl("")
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "control-center"; size: 16; bold: true }
        }
    }
    Component { id: clock; ClockButton {} }
}
