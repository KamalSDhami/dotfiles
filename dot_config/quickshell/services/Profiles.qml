pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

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

    property bool autoHandled: false
    property string savedMode: ""
    property bool stateLoaded: false
    readonly property string statePath: Theme.home + "/.local/state/dotfiles/battery.json"

    function refresh() { getP.running = true }
    function apply(id) {
        if (!available) return
        current = id
        setP.command = ["busctl", "--system", "set-property", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile", "s", id]
        setP.running = true
    }
    function set(id) {
        if (!available) return
        savedMode = ""
        saveState()
        apply(id)
    }

    function saveState() {
        stateView.setText(JSON.stringify({ autoHandled: autoHandled, savedMode: savedMode }))
    }

    function sync() {
        if (!Sys.watchdog || !stateLoaded || !available) return
        if (Sys.batteryReady && !Sys.pluggedIn && Sys.level <= 20 && !autoHandled) {
            autoHandled = true
            if (current !== "power-saver") {
                savedMode = current
                apply("power-saver")
            }
            saveState()
        } else if (Sys.pluggedIn && autoHandled) {
            if (savedMode !== "" && current === "power-saver") apply(savedMode)
            autoHandled = false
            savedMode = ""
            saveState()
        }
    }

    onAvailableChanged: sync()
    Connections {
        target: Sys
        function onLevelChanged() { root.sync() }
        function onPluggedInChanged() { root.sync() }
        function onBatteryReadyChanged() { root.sync() }
    }

    Component.onCompleted: refresh()

    FileView {
        id: stateView
        path: root.statePath
        printErrors: false
        onLoaded: {
            try {
                const o = JSON.parse(text())
                root.autoHandled = !!o.autoHandled
                root.savedMode = o.savedMode || ""
            } catch (err) {}
            root.stateLoaded = true
            root.sync()
        }
        onLoadFailed: {
            root.stateLoaded = true
            root.sync()
        }
    }

    Process {
        id: getP
        command: ["busctl", "--system", "get-property", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile"]
        stdout: StdioCollector { onStreamFinished: { const t = text.trim().replace(/^s\s+"|"$/g, ""); root.current = t; root.available = t !== "" } }
        onExited: code => { if (code !== 0) { root.available = false; root.current = "" } }
    }
    Process { id: setP; onExited: root.refresh() }
}
