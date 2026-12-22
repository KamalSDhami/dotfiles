import Quickshell
import Quickshell.Io
import QtQuick
import "../services"

// Clipboard grid over the history Vicinae already stores (history.py, read-only).
// No watcher of its own: the list is re-read each time the panel opens.
// qs ipc call clipboard toggle
Scope {
    id: root
    property var items: []
    property int encrypted: 0
    property string error: ""
    property bool loaded: false
    property string raw: ""

    function reload() { if (!reader.running) reader.running = true }
    function copy(item) {
        Ui.close()
        Quickshell.execDetached(["sh", "-c", '[ -r "$2" ] && exec wl-copy --type "$1" < "$2"', "sh", item.mime, item.path])
    }

    Process {
        id: reader
        command: ["python3", Quickshell.shellDir + "/clipboard/history.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === root.raw) return
                try {
                    const o = JSON.parse(text)
                    root.raw = text
                    root.encrypted = o.encrypted
                    root.error = o.error
                    root.items = o.items
                    root.loaded = true
                } catch (e) { console.warn("clipboard history: " + e) }
            }
        }
    }
    Component.onCompleted: reload()

    Variants {
        model: Quickshell.screens
        ClipboardPanel {
            required property var modelData
            screen: modelData
            history: root
        }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { Ui.toggle("clipboard") }
        function open(): void { Ui.show("clipboard") }
        function close(): void { if (Ui.open === "clipboard") Ui.close() }
    }
}
