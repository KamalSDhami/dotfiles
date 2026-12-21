pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wi-Fi networks through nmcli: list, scan, connect (with password), saved profiles, forget.
// Never touches the active connection unless the user clicks Disconnect or another network.
Singleton {
    id: root

    property var networks: []
    property var saved: []
    property bool scanning: false
    property string busySsid: ""
    property string errorSsid: ""
    property string errorText: ""
    property string askSsid: ""
    property bool watch: false
    property string rawNetworks: ""

    // ---- terse-mode parsing: fields are separated by ":" and "\:" is a literal colon ----
    function splitTerse(line) {
        const out = []
        let cur = ""
        for (let i = 0; i < line.length; i++) {
            const c = line[i]
            if (c === "\\" && i + 1 < line.length) { cur += line[++i]; continue }
            if (c === ":") { out.push(cur); cur = ""; continue }
            cur += c
        }
        out.push(cur)
        return out
    }

    function parseNetworks(text) {
        const byName = {}
        for (const line of text.split("\n")) {
            if (!line) continue
            const f = splitTerse(line)
            if (f.length < 4 || f[1] === "") continue
            const sig = parseInt(f[2]) || 0
            const n = { ssid: f[1], signal: sig, level: sig > 66 ? 3 : sig > 33 ? 2 : 1, secure: f[3] !== "" && f[3] !== "--", active: f[0] === "*" }
            const old = byName[n.ssid]
            if (!old || n.active || (!old.active && n.signal > old.signal)) byName[n.ssid] = n
        }
        const list = Object.keys(byName).map(k => byName[k])
        for (const n of list) n.known = savedProfile(n.ssid) !== ""
        list.sort((a, b) => (b.active - a.active) || (b.known - a.known) || (b.signal - a.signal))
        return list
    }

    function savedProfile(ssid) {
        for (const s of saved) if (s.ssid === ssid) return s.name
        return ""
    }

    readonly property var active: networks.find(n => n.active) || null
    readonly property var known: networks.filter(n => !n.active && n.known)
    readonly property var others: networks.filter(n => !n.active && !n.known)
    readonly property var away: saved.filter(s => !networks.some(n => n.ssid === s.ssid))

    function refresh() {
        if (!savedP.running) savedP.running = true
    }
    function list() {
        if (!lister.running) lister.running = true
    }
    function scan() {
        scanning = true
        scanner.running = true
    }

    function connect(ssid, password) {
        errorSsid = ""
        errorText = ""
        busySsid = ssid
        const profile = savedProfile(ssid)
        wasSaved = profile !== ""
        connecting = ssid
        if (profile !== "" && !password) connector.command = ["nmcli", "-w", "25", "connection", "up", "id", profile]
        else if (password) connector.command = ["nmcli", "-w", "25", "dev", "wifi", "connect", ssid, "password", password]
        else connector.command = ["nmcli", "-w", "25", "dev", "wifi", "connect", ssid]
        connector.running = true
    }
    property string connecting: ""
    property bool wasSaved: false

    function disconnect() {
        const a = active
        if (!a) return
        const profile = savedProfile(a.ssid)
        if (profile !== "") { disconnector.command = ["nmcli", "connection", "down", "id", profile]; disconnector.running = true }
    }
    function forget(ssid) {
        const profile = savedProfile(ssid)
        if (profile === "") return
        forgetter.command = ["nmcli", "connection", "delete", "id", profile]
        forgetter.running = true
    }

    function failText(err) {
        if (err.indexOf("Secrets were required") >= 0 || err.indexOf("(7)") >= 0 || err.indexOf("802-1x") >= 0) return "Incorrect password"
        if (err.indexOf("No network with SSID") >= 0) return "Network not in range"
        if (err.indexOf("Timeout") >= 0 || err.indexOf("timeout") >= 0) return "Timed out"
        return "Could not connect"
    }

    onWatchChanged: {
        if (watch) { refresh(); scan() }
        else { askSsid = ""; errorSsid = "" }
    }
    Timer {
        interval: 7000
        repeat: true
        running: root.watch && root.askSsid === "" && root.busySsid === ""
        onTriggered: root.refresh()
    }

    Process {
        id: savedP
        command: ["sh", "-c", "nmcli -t -f UUID,TYPE connection show | while IFS=: read -r uuid type; do [ \"$type\" = 802-11-wireless ] && printf '%s\\t%s\\n' \"$(nmcli -g connection.id connection show uuid \"$uuid\")\" \"$(nmcli -g 802-11-wireless.ssid connection show uuid \"$uuid\")\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.split("\n")) {
                    const f = line.split("\t")
                    if (f.length === 2 && f[0]) out.push({ name: f[0], ssid: f[1] || f[0] })
                }
                root.saved = out
                root.list()
            }
        }
    }
    Process {
        id: lister
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.askSsid !== "") return
                if (text === root.rawNetworks) return
                root.rawNetworks = text
                root.networks = root.parseNetworks(text)
            }
        }
    }
    Process {
        id: scanner
        command: ["nmcli", "dev", "wifi", "rescan"]
        onExited: { root.scanning = false; root.refresh() }
    }
    Process {
        id: connector
        stderr: StdioCollector { id: connErr }
        onExited: code => {
            const ssid = root.connecting
            root.busySsid = ""
            if (code === 0) { root.askSsid = ""; root.errorSsid = "" }
            else {
                root.errorSsid = ssid
                root.errorText = root.failText(connErr.text)
                if (!root.wasSaved) {
                    cleanup.command = ["nmcli", "connection", "delete", "id", ssid]
                    cleanup.running = true
                }
            }
            root.rawNetworks = ""
            root.refresh()
        }
    }
    Process { id: cleanup; onExited: root.refresh() }
    Process { id: disconnector; onExited: { root.rawNetworks = ""; root.refresh() } }
    Process { id: forgetter; onExited: { root.rawNetworks = ""; root.refresh() } }
}
