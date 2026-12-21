pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Power mode through the net.hadess.PowerProfiles DBus API (power-profiles-daemon, or tuned-ppd which is installed here).
Singleton {
    id: root
    property bool available: false
    property string current: ""
    readonly property var modes: [
        { id: "power-saver", label: "Power Saver", icon: "moon" },
        { id: "balanced", label: "Balanced", icon: "sun-dim" },
        { id: "performance", label: "Performance", icon: "lightning" }
    ]

    function refresh() { getP.running = true }
    function set(id) {
        if (!available) return
        current = id
        setP.command = ["busctl", "--system", "set-property", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile", "s", id]
        setP.running = true
    }

    Component.onCompleted: refresh()

    Process {
        id: getP
        command: ["busctl", "--system", "get-property", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile"]
        stdout: StdioCollector { onStreamFinished: { const t = text.trim().replace(/^s\s+"|"$/g, ""); root.available = t !== ""; root.current = t } }
        onExited: code => { if (code !== 0) { root.available = false; root.current = "" } }
    }
    Process { id: setP; onExited: root.refresh() }
}
