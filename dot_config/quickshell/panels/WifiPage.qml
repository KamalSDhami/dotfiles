import QtQuick
import "../common"
import "../services"

Item {
    id: page
    readonly property bool shown: Ui.open === "control" && Ui.ccPage === "wifi"
    implicitHeight: 50 + view.height + 8
    onShownChanged: Wifi.watch = shown

    readonly property var rows: {
        const out = []
        if (!Sys.wifiOn) return out
        const a = Wifi.active
        if (a) out.push({ type: "net", n: a })
        if (Wifi.known.length) { out.push({ type: "section", text: "Known Networks" }); for (const n of Wifi.known) out.push({ type: "net", n: n }) }
        if (Wifi.others.length) { out.push({ type: "section", text: "Other Networks" }); for (const n of Wifi.others) out.push({ type: "net", n: n }) }
        if (Wifi.away.length) { out.push({ type: "section", text: "Saved, Not in Range" }); for (const s of Wifi.away) out.push({ type: "away", s: s }) }
        return out
    }

    function activate(n) {
        if (n.active || Wifi.busySsid !== "") return
        if (n.known || !n.secure) { Wifi.askSsid = ""; Wifi.connect(n.ssid, "") }
        else { Wifi.errorSsid = ""; Wifi.askSsid = Wifi.askSsid === n.ssid ? "" : n.ssid }
    }

    PageHeader {
        id: head
        width: parent.width
        title: "Wi-Fi"
        Spinner { visible: Wifi.scanning; running: Wifi.scanning; anchors.verticalCenter: parent.verticalCenter }
        Chip { visible: !Wifi.scanning && Sys.wifiOn; text: "Scan"; anchors.verticalCenter: parent.verticalCenter; onClicked: Wifi.scan() }
        Switch { anchors.verticalCenter: parent.verticalCenter; checked: Sys.wifiOn; onToggled: Sys.toggleWifi() }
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
                    readonly property var rowData: modelData
                    width: col.width
                    sourceComponent: modelData.type === "section" ? sec : modelData.type === "net" ? net : away
            Component {
                id: sec
                Section { width: parent ? parent.width : 300; text: rowData.text }
            }

            Component {
                id: away
                ListRow {
                    id: ar
                    glyph: "wifi-none"
                    dim: true
                    title: rowData.s.name
                    subtitle: "Not in range"
                    Chip { visible: ar.hovered; text: "Forget"; danger: true; anchors.verticalCenter: parent.verticalCenter; onClicked: Wifi.forget(rowData.s.ssid) }
                }
            }

            Component {
                id: net
                Column {
                    id: netCol
                    readonly property var n: rowData.n
                    readonly property bool asking: Wifi.askSsid === n.ssid
                    width: parent ? parent.width : 300

                    ListRow {
                        id: r
                        glyph: n.level === 3 ? "wifi-high" : n.level === 2 ? "wifi-medium" : "wifi-low"
                        glyphOn: n.active
                        title: n.ssid
                        subtitle: Wifi.busySsid === n.ssid ? "Connecting…" : n.active ? "Connected" : n.known ? "Known network" : ""
                        subtitleColor: n.active ? Theme.primary : Theme.fgDim
                        checked: n.active
                        busy: Wifi.busySsid === n.ssid
                        onClicked: page.activate(n)
                        Icon { visible: n.secure && !n.active && !r.hovered; anchors.verticalCenter: parent.verticalCenter; name: "lock-simple"; size: 13; color: Theme.fgDim }
                        Chip { visible: r.hovered && n.active; text: "Disconnect"; anchors.verticalCenter: parent.verticalCenter; onClicked: Wifi.disconnect() }
                        Chip { visible: r.hovered && n.known && !n.active; text: "Forget"; danger: true; anchors.verticalCenter: parent.verticalCenter; onClicked: Wifi.forget(n.ssid) }
                    }

                    Item {
                        visible: netCol.asking
                        width: parent.width
                        height: visible ? 46 : 0
                        Rectangle {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 28 - join.width - 8
                            height: 32
                            radius: 10
                            color: Theme.alpha(Theme.fg, 0.1)
                            border.width: 1
                            border.color: pw.activeFocus ? Theme.primary : Theme.alpha(Theme.fg, 0.14)
                            TextInput {
                                id: pw
                                anchors.fill: parent
                                anchors.leftMargin: 11
                                anchors.rightMargin: 11
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                passwordCharacter: "•"
                                color: Theme.fg
                                selectionColor: Theme.primary
                                selectedTextColor: Theme.primaryFg
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                clip: true
                                onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                                Keys.onEscapePressed: e => { Wifi.askSsid = ""; e.accepted = true }
                                onAccepted: if (text.length >= 8) Wifi.connect(n.ssid, text)
                                Label {
                                    visible: pw.text === ""
                                    anchors.fill: parent
                                    text: "Password"
                                    color: Theme.fgFaint
                                }
                            }
                        }
                        Chip {
                            id: join
                            x: parent.width - width - 14
                            anchors.verticalCenter: parent.verticalCenter
                            prominent: true
                            text: Wifi.busySsid === n.ssid ? "Joining…" : "Join"
                            opacity: pw.text.length >= 8 ? 1 : 0.5
                            onClicked: if (pw.text.length >= 8) Wifi.connect(n.ssid, pw.text)
                        }
                    }
                    Label {
                        visible: Wifi.errorSsid === n.ssid && Wifi.errorText !== ""
                        x: 48
                        height: visible ? 20 : 0
                        text: Wifi.errorText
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
            visible: !Sys.wifiOn || (page.rows.length === 0 && !Wifi.scanning)
            anchors.centerIn: parent
            text: !Sys.wifiOn ? "Wi-Fi is turned off" : "No networks found"
            color: Theme.fgDim
        }
    }
}
