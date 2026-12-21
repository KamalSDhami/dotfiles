pragma Singleton
import QtQuick
import Quickshell
import "../common"
import Quickshell.Io

// Wallpaper list + thumbnails, from `wallpaper index` (see ~/.local/bin/wallpaper).
Singleton {
    id: root
    property var items: []
    property var moods: []
    property bool loading: false
    property string current: ""
    readonly property string script: Theme.bin + "/wallpaper"

    function reload() {
        if (!indexer.running) { loading = true; indexer.running = true }
    }
    function apply(path) {
        setter.command = [script, "set", path]
        setter.running = true
    }
    function random(mood) {
        setter.command = mood ? [script, "random", mood] : [script, "random"]
        setter.running = true
    }

    Component.onCompleted: reload()

    Process {
        id: indexer
        command: [root.script, "index"]
        stdout: StdioCollector {
            onStreamFinished: {
                const items = []
                const moods = []
                for (const line of text.split("\n")) {
                    const f = line.split("\t")
                    if (f[0] === "M" && f[1]) moods.push(f[1])
                    else if (f[0] === "W" && f.length >= 4)
                        items.push({ mood: f[1], path: f[2], thumb: f[3], name: f[2].split("/").pop().replace(/\.[^.]+$/, "") })
                }
                root.moods = moods
                root.items = items
                root.loading = false
            }
        }
        onExited: root.loading = false
    }
    Process { id: setter }

    FileView {
        path: Theme.home + "/.local/state/dotfiles/wallpaper"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.current = text().trim()
    }
}
