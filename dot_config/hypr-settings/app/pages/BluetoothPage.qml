import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"
import Quickshell.Bluetooth

Page {
    id: page
    readonly property var adapter: Sys.btAdapter
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var mine: devices.filter(d => d.paired || d.bonded).sort((a, b) => (b.connected - a.connected) || (a.name || "").localeCompare(b.name || ""))
    readonly property var nearby: devices.filter(d => !(d.paired || d.bonded) && named(d))

    function scan() {
        if (adapter && adapter.enabled) { adapter.discovering = true; stop.restart() }
    }
    Component.onCompleted: scan()
    Component.onDestruction: if (adapter && !BtPair.busy) adapter.discovering = false
    onAdapterChanged: scan()
    Connections { target: page.adapter; function onEnabledChanged() { page.scan() } }
    Timer { id: stop; interval: 30000; onTriggered: if (page.adapter && !BtPair.busy) page.adapter.discovering = false }

    function named(d) {
        const n = d.name || d.deviceName || ""
        return n !== "" && n.replace(/-/g, ":") !== d.address
    }
    function glyph(d) {
        const i = d.icon || ""
        const map = [["headset", "headphones"], ["headphones", "headphones"], ["audio", "speaker-hifi"], ["keyboard", "keyboard"], ["mouse", "mouse"], ["phone", "device-mobile"], ["computer", "laptop"], ["watch", "watch"], ["gaming", "game-controller"]]
        const hit = map.find(m => i.indexOf(m[0]) >= 0)
        return hit ? hit[1] : "bluetooth"
    }
    function status(d) {
        if (d.state === BluetoothDeviceState.Connecting) return "Connecting…"
        if (d.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…"
        if (d.connected) return d.batteryAvailable ? "Connected · " + Math.round(d.battery <= 1 ? d.battery * 100 : d.battery) + "% battery" : "Connected"
        return "Not connected"
    }

    Group {
        SettingRow {
            label: "Bluetooth"
            icon: Sys.btOn ? "bluetooth" : "bluetooth-slash"
            iconOn: Sys.btOn
            detail: !page.adapter ? "No adapter" : !Sys.btOn ? "Off" : "On, as “" + page.adapter.name + "”"
            Toggle { checked: Sys.btOn; onToggled: Sys.toggleBluetooth() }
        }
        SettingRow {
            visible: Sys.btOn
            label: "Visible to other devices"
            Toggle { checked: !!page.adapter && page.adapter.discoverable; onToggled: page.adapter.discoverable = !checked }
        }
    }

    Group {
        visible: Sys.btOn && page.mine.length > 0
        title: "My Devices"
        Repeater {
            model: page.mine
            delegate: SettingRow {
                required property var modelData
                readonly property bool moving: modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting
                icon: page.glyph(modelData)
                iconOn: modelData.connected
                label: modelData.name || modelData.deviceName
                detail: page.status(modelData)
                busy: moving
                Btn { text: modelData.connected ? "Disconnect" : "Connect"; active: !moving; onClicked: modelData.connected ? modelData.disconnect() : modelData.connect() }
                Btn { text: "Forget"; danger: true; onClicked: Popups.open(forgetSheet, { device: modelData }) }
            }
        }
    }

    Group {
        visible: Sys.btOn
        title: "Nearby Devices"
        footer: "Put the device in pairing mode, then press Pair."
        trailing: [
            Spinner { visible: !!page.adapter && page.adapter.discovering; running: visible; anchors.verticalCenter: parent.verticalCenter },
            Btn { text: "Scan"; active: !!page.adapter && !page.adapter.discovering; onClicked: page.scan() }
        ]
        SettingRow {
            visible: page.nearby.length === 0
            label: page.adapter && page.adapter.discovering ? "Searching…" : "No devices found"
        }
        Repeater {
            model: page.nearby
            delegate: Column {
                id: dc
                required property var modelData
                readonly property bool mine: BtPair.address === modelData.address
                readonly property bool ask: mine && (BtPair.state === "confirm" || BtPair.state === "display" || BtPair.state === "pin")
                width: parent ? parent.width : 400
                SettingRow {
                    icon: page.glyph(dc.modelData)
                    label: dc.modelData.name || dc.modelData.deviceName
                    detail: !dc.mine ? "" : BtPair.state === "failed" ? BtPair.message : BtPair.busy ? "Pairing…" : ""
                    detailColor: BtPair.state === "failed" ? Theme.error : Theme.fgDim
                    busy: dc.mine && (BtPair.state === "pairing" || BtPair.state === "connecting")
                    Btn { text: "Pair"; active: !BtPair.busy; onClicked: BtPair.start(dc.modelData.address) }
                }
                SettingRow {
                    visible: dc.ask
                    label: BtPair.state === "pin" ? "Enter PIN" : "Passkey " + BtPair.passkey
                    detail: BtPair.state === "display" ? "Type it on the device, then press Enter there" : ""
                    Field { id: pin; visible: BtPair.state === "pin"; width: 110; implicitHeight: 26; onAccepted: BtPair.answer(text) }
                    Btn { text: "Cancel"; onClicked: BtPair.cancel() }
                    Btn { visible: BtPair.state !== "display"; primary: true; text: "Pair"; onClicked: BtPair.answer(BtPair.state === "pin" ? pin.text : "yes") }
                }
            }
        }
    }

    Component {
        id: forgetSheet
        Sheet {
            readonly property var device: Popups.args.device
            title: "Forget “" + (device ? device.name || device.deviceName : "") + "”?"
            message: "You will have to pair it again to use it."
            buttons: [
                Btn { text: "Cancel"; onClicked: Popups.close() },
                Btn { text: "Forget"; danger: true; onClicked: { device.forget(); Popups.close() } }
            ]
        }
    }
}
