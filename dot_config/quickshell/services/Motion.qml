pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Reduced motion for the window-management pieces (bar auto-hide, Mission Control): ms(n) is n, or 0 when
// the desktop asks for less motion. Source: Theme.reduceMotion (GNOME's "enable-animations" = false)
// or the file ~/.local/state/dotfiles/reduce-motion.
Singleton {
    id: root
    property bool fileReduce: false
    readonly property bool reduce: Theme.reduceMotion || fileReduce
    function ms(n) { return reduce ? 0 : n }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/dotfiles/reduce-motion"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.fileReduce = true
        onLoadFailed: root.fileReduce = false
    }
}
