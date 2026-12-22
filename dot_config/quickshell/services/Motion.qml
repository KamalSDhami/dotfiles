pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Reduced motion. On when GNOME's "enable-animations" is false, or when
// ~/.local/state/dotfiles/reduce-motion exists. Animations in the window-management
// pieces (bar auto-hide, Mission Control) read ms() for their durations, so 0 = instant.
Singleton {
    id: root
    property bool gsReduce: false
    property bool fileReduce: false
    readonly property bool reduce: gsReduce || fileReduce
    function ms(n) { return reduce ? 0 : n }

    function fromGs(t) { gsReduce = String(t).indexOf("false") >= 0 }

    Process {
        command: ["gsettings", "get", "org.gnome.desktop.interface", "enable-animations"]
        running: true
        stdout: StdioCollector { onStreamFinished: root.fromGs(text) }
    }
    Process {
        command: ["gsettings", "monitor", "org.gnome.desktop.interface", "enable-animations"]
        running: true
        stdout: SplitParser { onRead: line => root.fromGs(line) }
    }
    FileView {
        path: Quickshell.env("HOME") + "/.local/state/dotfiles/reduce-motion"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.fileReduce = true
        onLoadFailed: root.fileReduce = false
    }
}
