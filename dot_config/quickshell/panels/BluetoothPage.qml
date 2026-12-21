import QtQuick
import Quickshell.Bluetooth
import "../common"
import "../services"

Item {
    id: page
    readonly property bool shown: Ui.open === "control" && Ui.ccPage === "bluetooth"
    readonly property var adapter: Sys.btAdapter
    implicitHeight: 50 + view.height + 8

    onShownChanged: {
        if (shown && adapter && adapter.enabled) { adapter.discovering = true; stopScan.restart() }
        else if (adapter && !BtPair.busy) adapter.discovering = false
    }
    Connections {
        target: page.adapter
        function onEnabledChanged() { if (page.shown && page.adapter.enabled) { page.adapter.discovering = true; stopScan.restart() } }
    }
    Timer { id: stopScan; interval: 30000; onTriggered: if (page.adapter && !BtPair.busy) page.adapter.discovering = false }

    function named(d) {
        const n = d.name || d.deviceName || ""
        return n !== "" && n.replace(/-/g, ":") !== d.address
    }
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var mine: devices.filter(d => d.paired || d.bonded).sort((a, b) => (b.connected - a.connected) || (a.name || "").localeCompare(b.name || ""))
    readonly property var nearby: devices.filter(d => !(d.paired || d.bonded) && named(d))
    readonly property var rows: {
        const out = []
        if (!adapter || !adapter.enabled) return out
        if (mine.length) { out.push({ type: "section", text: "My Devices" }); for (const d of mine) out.push({ type: "dev", d: d, mine: true }) }
        if (nearby.length || BtPair.busy) { out.push({ type: "section", text: "Nearby Devices" }); for (const d of nearby) out.push({ type: "dev", d: d, mine: false }) }
        return out
    }

    function glyph(d) {
        const i = d.icon || ""
        if (i.indexOf("headset") >= 0 || i.indexOf("headphones") >= 0) return "headphones"
        if (i.indexOf("audio-card") >= 0 || i.indexOf("speaker") >= 0) return "speaker-hifi"
        if (i.indexOf("keyboard") >= 0) return "keyboard"
        if (i.indexOf("mouse") >= 0) return "mouse"
        if (i.indexOf("phone") >= 0) return "device-mobile"
        if (i.indexOf("computer") >= 0) return "laptop"
        if (i.indexOf("watch") >= 0) return "watch"
        if (i.indexOf("input-gaming") >= 0) return "game-controller"
        return "bluetooth"
    }
    function status(d) {
        if (d.state === BluetoothDeviceState.Connecting) return "Connecting…"
        if (d.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…"
        if (d.connected) return d.batteryAvailable ? "Connected · " + Math.round(d.battery <= 1 ? d.battery * 100 : d.battery) + "%" : "Connected"
        return d.paired || d.bonded ? "Not Connected" : ""
    }
    function activate(d, mine) {
        if (mine) {
            if (d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting) return
            d.connected ? d.disconnect() : d.connect()
        } else if (!BtPair.busy) BtPair.start(d.address)
    }

    PageHeader {
        id: head
        width: parent.width
        title: "Bluetooth"
        Spinner { visible: !!page.adapter && page.adapter.discovering; anchors.verticalCenter: parent.verticalCenter }
        Chip {
            visible: !!page.adapter && page.adapter.enabled && !page.adapter.discovering
            text: "Scan"
            anchors.verticalCenter: parent.verticalCenter
            onClicked: { page.adapter.discovering = true; stopScan.restart() }
        }
        Switch { anchors.verticalCenter: parent.verticalCenter; checked: Sys.btOn; onToggled: Sys.toggleBluetooth() }
    }

    Flickable {
        id: view
        y: head.height
        width: parent.width
        height: Math.min(Math.max(col.implicitHeight, emptyLabel.visible ? 70 : 0), 372)
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: col
            width: view.width
            Repeater {
                model: page.rows
                delegate: Loader {
                    id: ld
                    required property var modelData
                    width: col.width
                    sourceComponent: modelData.type === "section" ? sec : dev

                    Component {
                        id: sec
                        Section { width: ld.width; text: ld.modelData.text }
                    }
                    Component {
                        id: dev
                        Column {
                            id: dc
                            readonly property var d: ld.modelData.d
                            readonly property bool isMine: ld.modelData.mine
                            readonly property bool pairingThis: BtPair.address === d.address && (BtPair.busy || BtPair.state === "failed" || BtPair.state === "done")
                            width: ld.width

                            ListRow {
                                id: r
                                glyph: page.glyph(dc.d)
                                glyphOn: dc.d.connected
                                title: dc.d.name || dc.d.deviceName
                                subtitle: dc.pairingThis && BtPair.busy ? "Pairing…" : page.status(dc.d)
                                subtitleColor: dc.d.connected ? Theme.primary : Theme.fgDim
                                busy: dc.d.state === BluetoothDeviceState.Connecting || dc.d.state === BluetoothDeviceState.Disconnecting || (dc.pairingThis && (BtPair.state === "pairing" || BtPair.state === "connecting"))
                                onClicked: page.activate(dc.d, dc.isMine)
                                Chip { visible: r.hovered && dc.isMine; text: "Forget"; danger: true; anchors.verticalCenter: parent.verticalCenter; onClicked: dc.d.forget() }
                            }

                            Item {
                                visible: dc.pairingThis && (BtPair.state === "confirm" || BtPair.state === "display" || BtPair.state === "pin")
                                width: parent.width
                                height: visible ? 50 : 0
                                Label {
                                    x: 48
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: BtPair.state === "pin" ? "Enter PIN" : "Passkey  " + BtPair.passkey
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 14
                                }
                                Row {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6
                                    Chip { text: "Cancel"; onClicked: BtPair.cancel() }
                                    Chip { visible: BtPair.state === "confirm"; prominent: true; text: "Pair"; onClicked: BtPair.answer("yes") }
                                    Rectangle {
                                        visible: BtPair.state === "pin"
                                        width: 70; height: 22; radius: 11
                                        color: Theme.alpha(Theme.fg, 0.12)
                                        TextInput {
                                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                            verticalAlignment: TextInput.AlignVCenter
                                            color: Theme.fg; font.family: Theme.fontFamily; font.pixelSize: 12
                                            onVisibleChanged: if (visible) forceActiveFocus()
                                            onAccepted: BtPair.answer(text)
                                        }
                                    }
                                }
                            }
                            Label {
                                visible: dc.pairingThis && BtPair.state === "failed"
                                x: 48
                                height: visible ? 20 : 0
                                text: BtPair.message
                                color: Theme.error
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }
        Label {
            id: emptyLabel
            visible: !page.adapter || !page.adapter.enabled || (page.rows.length === 0)
            anchors.centerIn: parent
            text: !page.adapter ? "No Bluetooth adapter" : !page.adapter.enabled ? "Bluetooth is turned off" : (page.adapter.discovering ? "Searching for devices…" : "No devices found")
            color: Theme.fgDim
        }
    }
}
