import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    id: page
    Component.onCompleted: Wifi.watch = true
    Component.onDestruction: Wifi.watch = false

    function bars(n) { return n.level === 3 ? "wifi-high" : n.level === 2 ? "wifi-medium" : "wifi-low" }
    function join(n) {
        if (Wifi.busySsid !== "") return
        if (n.known || !n.secure) Wifi.connect(n.ssid, "")
        else { Wifi.errorSsid = ""; Popups.open(passwordSheet, { ssid: n.ssid }) }
    }
    function details(ssid, active) {
        Net.load(ssid, Wifi.savedProfile(ssid), active)
        Popups.open(detailsSheet, { ssid: ssid, active: active })
    }
    function status(ssid, fallback) {
        if (Wifi.busySsid === ssid) return "Connecting…"
        if (Wifi.errorSsid === ssid) return Wifi.errorText
        return fallback
    }

    Group {
        SettingRow {
            label: "Wi-Fi"
            icon: Sys.wifiOn ? "wifi-high" : "wifi-slash"
            iconOn: Sys.wifiOn
            detail: !Sys.hasWifi ? "No Wi-Fi adapter" : !Sys.wifiOn ? "Off" : Wifi.active ? "Connected to " + Wifi.active.ssid : "Not connected"
            Toggle { checked: Sys.wifiOn; onToggled: Sys.toggleWifi() }
        }
        SettingRow {
            visible: Sys.wifiOn && !!Wifi.active
            icon: Wifi.active ? page.bars(Wifi.active) : "wifi-high"
            label: Wifi.active ? Wifi.active.ssid : ""
            detail: "Connected"
            detailColor: Theme.accent
            checked: true
            Btn { text: "Details…"; onClicked: page.details(Wifi.active.ssid, true) }
        }
    }

    Group {
        visible: Sys.wifiOn && (Wifi.known.length + Wifi.away.length) > 0
        title: "Known Networks"
        Repeater {
            model: Wifi.known
            delegate: SettingRow {
                required property var modelData
                icon: page.bars(modelData)
                label: modelData.ssid
                detail: page.status(modelData.ssid, "")
                detailColor: Wifi.errorSsid === modelData.ssid ? Theme.error : Theme.fgDim
                busy: Wifi.busySsid === modelData.ssid
                Btn { text: "Connect"; visible: parent.parent.hovered; onClicked: page.join(modelData) }
                Btn { text: "Details…"; onClicked: page.details(modelData.ssid, false) }
            }
        }
        Repeater {
            model: Wifi.away
            delegate: SettingRow {
                required property var modelData
                icon: "wifi-none"
                label: modelData.ssid
                detail: "Not in range"
                Btn { text: "Details…"; onClicked: page.details(modelData.ssid, false) }
            }
        }
    }

    Group {
        visible: Sys.wifiOn
        title: "Other Networks"
        trailing: [
            Spinner { visible: Wifi.scanning; running: Wifi.scanning; anchors.verticalCenter: parent.verticalCenter },
            Btn { text: "Scan"; active: !Wifi.scanning; onClicked: Wifi.scan() }
        ]
        Repeater {
            model: Wifi.others
            delegate: SettingRow {
                required property var modelData
                icon: page.bars(modelData)
                label: modelData.ssid
                detail: page.status(modelData.ssid, "")
                detailColor: Wifi.errorSsid === modelData.ssid ? Theme.error : Theme.fgDim
                busy: Wifi.busySsid === modelData.ssid
                clickable: true
                onClicked: page.join(modelData)
                Icon { visible: modelData.secure; anchors.verticalCenter: parent.verticalCenter; name: "lock-simple"; size: 13; color: Theme.fgDim }
            }
        }
        SettingRow {
            label: "Other Network…"
            detail: "Join a hidden network by name"
            icon: "plus-circle"
            clickable: true
            onClicked: { Net.joinError = ""; Popups.open(hiddenSheet) }
        }
    }

    Component {
        id: passwordSheet
        Sheet {
            id: sheet
            readonly property string ssid: Popups.args.ssid || ""
            readonly property bool busy: Wifi.busySsid === ssid
            function go() { if (pw.text.length >= 8 && !busy) Wifi.connect(ssid, pw.text) }
            title: "Enter the password for “" + ssid + "”"
            message: Wifi.errorSsid === ssid ? Wifi.errorText : ""
            Connections {
                target: Wifi
                function onBusySsidChanged() { if (Wifi.busySsid === "" && Wifi.errorSsid !== sheet.ssid) Popups.close() }
            }
            Field { id: pw; width: parent.width; secret: !show.checked; placeholder: "Password"; onAccepted: sheet.go(); Component.onCompleted: focus_() }
            Row {
                spacing: 8
                height: 22
                Toggle { id: show; onToggled: checked = !checked }
                Label { height: 22; text: "Show password"; font.pixelSize: 12 }
            }
            buttons: [
                Btn { text: "Cancel"; onClicked: Popups.close() },
                Btn { text: sheet.busy ? "Joining…" : "Join"; primary: true; active: pw.text.length >= 8 && !sheet.busy; onClicked: sheet.go() }
            ]
        }
    }

    Component {
        id: hiddenSheet
        Sheet {
            id: sheet
            property string security: "wpa"
            readonly property bool ready: name.text !== "" && (security === "none" || pw.text.length >= 8) && !Net.joining
            function go() { if (ready) Net.joinHidden(name.text, security === "none" ? "" : pw.text) }
            title: "Join another network"
            message: Net.joinError
            Field { id: name; width: parent.width; placeholder: "Network name"; onAccepted: sheet.go(); Component.onCompleted: focus_() }
            Segmented {
                segment: 188
                options: [{ id: "wpa", label: "WPA / WPA2 / WPA3" }, { id: "none", label: "No password" }]
                current: sheet.security
                onPicked: id => sheet.security = id
            }
            Field { id: pw; visible: sheet.security !== "none"; width: parent.width; secret: true; placeholder: "Password"; onAccepted: sheet.go() }
            buttons: [
                Btn { text: "Cancel"; onClicked: Popups.close() },
                Btn { text: Net.joining ? "Joining…" : "Join"; primary: true; active: sheet.ready; onClicked: sheet.go() }
            ]
        }
    }

    Component {
        id: detailsSheet
        Sheet {
            id: sheet
            readonly property string ssid: Popups.args.ssid || ""
            readonly property bool current: !!Popups.args.active
            readonly property bool saved: Wifi.savedProfile(ssid) !== ""
            title: ssid
            Group {
                SettingRow {
                    visible: sheet.saved
                    label: "Join automatically"
                    Toggle { checked: !!Net.info.autoJoin; onToggled: Net.setAutoJoin(!checked) }
                }
                Repeater {
                    model: [
                        { label: "IP address", value: Net.info.ip }, { label: "Router", value: Net.info.router }, { label: "DNS", value: Net.info.dns },
                        { label: "Wi-Fi address", value: Net.info.mac }, { label: "Security", value: Net.info.security },
                        { label: "Signal", value: Net.info.signal }, { label: "Frequency", value: Net.info.frequency }
                    ].filter(e => !!e.value)
                    delegate: SettingRow {
                        required property var modelData
                        label: modelData.label
                        height: 34
                        Label { text: modelData.value; font.pixelSize: 12; color: Theme.fgDim; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
            }
            buttons: [
                Btn { visible: sheet.saved; danger: true; text: "Forget Network"; onClicked: { Wifi.forget(sheet.ssid); Popups.close() } },
                Btn { visible: sheet.current; text: "Disconnect"; onClicked: { Wifi.disconnect(); Popups.close() } },
                Btn { visible: sheet.saved && !sheet.current; text: "Connect"; onClicked: { Wifi.connect(sheet.ssid, ""); Popups.close() } },
                Btn { text: "Done"; primary: true; onClicked: Popups.close() }
            ]
        }
    }
}
