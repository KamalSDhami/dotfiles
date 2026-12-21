pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Backlight through brightnessctl. Polls only while a panel asks for it (watch = true).
Singleton {
    id: root
    property real value: 0.5
    property bool available: true
    property bool watch: false

    function refresh() { if (!reader.running) reader.running = true }
    function set(v) {
        root.value = Math.max(0.01, Math.min(1, v))
        writer.command = ["brightnessctl", "-q", "set", Math.round(root.value * 100) + "%"]
        writer.running = true
    }

    onWatchChanged: if (watch) refresh()
    Component.onCompleted: refresh()

    Timer { interval: 1500; repeat: true; running: root.watch; onTriggered: root.refresh() }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",")
                if (f.length >= 5) {
                    root.available = true
                    if (!writer.running) root.value = parseInt(f[3]) / 100
                } else root.available = false
            }
        }
        onExited: code => { if (code !== 0) root.available = false }
    }
    Process { id: writer }
}
