pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../services"

// What the shared Wifi service does not do: per-network details, auto-join, hidden networks.
Singleton {
    id: root
    property var info: ({})
    property bool joining: false
    property string joinError: ""
    property var target: null

    function load(ssid, profile, active) {
        target = { ssid: ssid, profile: profile, active: active }
        info = {}
        reader.running = false
        reader.command = ["sh", "-c",
            '[ -n "$2" ] && nmcli -t -f connection.autoconnect,802-11-wireless-security.key-mgmt connection show id "$2"\n' +
            'if [ "$3" = 1 ]; then dev=$(nmcli -t -f DEVICE,TYPE device | awk -F: \'$2=="wifi"{print $1; exit}\'); nmcli -t -f GENERAL.HWADDR,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS device show "$dev"; fi\n' +
            'nmcli -t -f SSID,SIGNAL,FREQ,SECURITY dev wifi list --rescan no | awk -v s="$1:" \'index($0,s)==1{print "AP:" $0; exit}\'',
            "sh", ssid, profile, active ? "1" : "0"]
        reader.running = true
    }
    function setAutoJoin(on) {
        if (!target || !target.profile) return
        info = Object.assign({}, info, { autoJoin: on })
        modify.command = ["nmcli", "connection", "modify", "id", target.profile, "connection.autoconnect", on ? "yes" : "no"]
        modify.running = true
    }
    function joinHidden(ssid, password) {
        joinError = ""
        joining = true
        hidden.ssid = ssid
        hidden.known = Wifi.savedProfile(ssid) !== ""
        const cmd = ["nmcli", "-w", "25", "device", "wifi", "connect", ssid]
        if (password) cmd.push("password", password)
        hidden.command = cmd.concat(["hidden", "yes"])
        hidden.running = true
    }

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: {
                const o = {}
                const dns = []
                for (const line of text.split("\n")) {
                    const f = Wifi.splitTerse(line)
                    if (f.length < 2) continue
                    const k = f[0], v = f.slice(1).join(":")
                    if (k === "connection.autoconnect") o.autoJoin = v === "yes"
                    else if (k === "GENERAL.HWADDR") o.mac = v
                    else if (k.startsWith("IP4.ADDRESS")) o.ip = v.split("/")[0]
                    else if (k === "IP4.GATEWAY") o.router = v
                    else if (k.startsWith("IP4.DNS")) dns.push(v)
                    else if (k === "AP" && f.length >= 5) { o.signal = f[2] + "%"; o.frequency = f[3]; o.security = f[4] || "None" }
                }
                if (dns.length) o.dns = dns.join(", ")
                root.info = o
            }
        }
    }
    Process { id: modify }
    Process {
        id: hidden
        property string ssid
        property bool known
        stderr: StdioCollector { id: herr }
        onExited: code => {
            root.joining = false
            if (code === 0) Popups.close()
            else {
                root.joinError = Wifi.failText(herr.text)
                if (!known) { drop.command = ["nmcli", "connection", "delete", "id", ssid]; drop.running = true }
            }
            Wifi.rawNetworks = ""
            Wifi.refresh()
        }
    }
    Process { id: drop }
}
