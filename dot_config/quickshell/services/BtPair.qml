pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Pairing through a short-lived bluetoothctl session that acts as the BlueZ agent,
// so passkey confirmation and PIN prompts can be answered in the Control Center.
Singleton {
    id: root

    property string address: ""
    property string state: "idle"      // idle | pairing | confirm | pin | display | connecting | done | failed
    property string passkey: ""
    property string message: ""
    readonly property bool busy: state !== "idle" && state !== "done" && state !== "failed"

    function clean(s) {
        return s.replace(/\x1b\[[0-9;]*[A-Za-z]/g, "").replace(/[\r\b]/g, "").replace(/\[bluetoothctl\]>\s*/g, "").trim()
    }

    function start(addr) {
        if (busy) return
        if (proc.running) proc.running = false
        address = addr
        state = "pairing"
        passkey = ""
        message = ""
        out.seen = 0
        proc.running = true
        kick.restart()
        timeout.restart()
    }
    function answer(text) {
        proc.write(text + "\n")
        state = "pairing"
    }
    function cancel() {
        if (!busy) { state = "idle"; return }
        proc.write("cancel-pairing " + address + "\nquit\n")
        state = "idle"
    }
    function reset() { if (!busy) { state = "idle"; message = "" } }

    function finish(ok, msg) {
        timeout.stop()
        state = ok ? "done" : "failed"
        message = msg || ""
        proc.write("quit\n")
        resetTimer.restart()
    }

    function handle(raw) {
        const line = clean(raw)
        if (!line) return
        let m
        if ((m = line.match(/Confirm passkey (\d+)/))) { passkey = m[1]; state = "confirm" }
        else if (/(Request|Enter) (PIN code|passkey)/i.test(line)) state = "pin"
        else if ((m = line.match(/Passkey:\s*(\d+)/)) || (m = line.match(/PIN code:\s*(\d+)/))) { passkey = m[1]; state = "display" }
        else if (/Pairing successful/.test(line)) {
            state = "connecting"
            proc.write("trust " + address + "\nconnect " + address + "\n")
        }
        else if (/Connection successful/.test(line)) finish(true, "")
        else if (/Failed to connect/.test(line)) finish(false, "Paired, but could not connect")
        else if (/not available/.test(line)) finish(false, "Device not found")
        else if (/Failed to pair/.test(line)) {
            finish(false, /Authentication (Failed|Rejected)/i.test(line) ? "Pairing rejected" : /Timeout/i.test(line) ? "Timed out" : "Pairing failed")
        }
    }

    Timer { id: kick; interval: 700; onTriggered: proc.write("agent KeyboardDisplay\ndefault-agent\npair " + root.address + "\n") }
    Timer { id: timeout; interval: 60000; onTriggered: root.finish(false, "Timed out") }
    Timer { id: resetTimer; interval: 4000; onTriggered: root.reset() }

    Process {
        id: proc
        command: ["bluetoothctl"]
        stdinEnabled: true
        stdout: StdioCollector {
            id: out
            waitForEnd: false
            property int seen: 0
            onDataChanged: {
                // prompts such as "Confirm passkey 123456 (yes/no):" arrive without a newline, so scan the tail too
                let buf = text.substring(seen)
                let nl
                while ((nl = buf.indexOf("\n")) >= 0) {
                    root.handle(buf.substring(0, nl))
                    seen += nl + 1
                    buf = buf.substring(nl + 1)
                }
                const tail = root.clean(buf)
                if (/(yes\/no\)|PIN code:|passkey):?\s*$/i.test(tail)) { root.handle(tail); seen += buf.length }
            }
        }
        onExited: { if (root.busy) { root.state = "failed"; root.message = "Pairing failed" } }
    }
}
