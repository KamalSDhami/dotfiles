pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The only door to ~/.config/hypr-settings/settings.json: every read and write goes through hypr-settings.
Singleton {
    id: root

    readonly property string cli: Quickshell.env("HOME") + "/.local/bin/hypr-settings"
    property var values: ({})
    property var monitors: ({})
    property string error: ""
    property bool loaded: false
    property var queue: []
    readonly property bool busy: writer.running || queue.length > 0

    function get(key, fallback) {
        const e = values[key]
        return e === undefined ? fallback : e.value
    }
    function changed(prefix) {
        for (const k in values) if (values[k].changed && (k === prefix || k.startsWith(prefix + "."))) return true
        return false
    }
    function set(key, value) {
        if (get(key, undefined) === value) return
        const next = Object.assign({}, values)
        next[key] = { value: value, changed: true }
        values = next
        push(["set", key, String(value)])
    }
    function reset(section) { push(["reset", section]) }
    function push(args) {
        error = ""
        const q = queue.filter(a => !(a[0] === "set" && args[0] === "set" && a[1] === args[1]))
        q.push(args)
        queue = q
        pump()
    }
    function pump() {
        if (writer.running || queue.length === 0) return
        const q = queue.slice()
        writer.command = [cli].concat(q.shift())
        queue = q
        writer.running = true
    }
    function refresh() { if (!reader.running) reader.running = true }

    Component.onCompleted: refresh()

    Process {
        id: reader
        command: [root.cli, "state"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const o = JSON.parse(text)
                    if (root.busy) return
                    root.values = o.values
                    root.monitors = o.monitors
                    root.loaded = true
                } catch (e) { root.error = "Could not read settings" }
            }
        }
    }
    Process {
        id: writer
        stderr: StdioCollector { id: err }
        onExited: code => {
            if (code !== 0) root.error = err.text.trim().split("\n").pop() || "Could not apply"
            if (root.queue.length) root.pump()
            else root.refresh()
        }
    }
}
