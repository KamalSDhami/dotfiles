pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../common"

// Mission Control state, and the desktop list as the shell sees it. The window is overview/Overview.qml.
// Desktops are changed only through conf/desktops.lua (the `desk` table inside Hyprland).
Singleton {
    id: root

    // "" = open on the focused monitor; a name = open on that monitor (qs ipc call overview openOn <name>)
    property string targetScreen: ""
    // drop target under a window being dragged: a desktop number, -1 = the "+" button, 0 = none
    property int dragOver: 0
    // app class -> desktop number ("Always open here")
    property var assigned: ({})

    function show() { Ui.show("overview") }
    function showOn(name) { targetScreen = name; Ui.show("overview") }
    function hide() { Ui.close() }
    function toggle() { if (Ui.open === "overview") Ui.close(); else Ui.show("overview") }

    // desktop numbers on a monitor, in order
    function desktopIds(monitor) {
        const ids = []
        if (!monitor) return ids
        for (const w of Hyprland.workspaces.values)
            if (w.id > 0 && w.id < 9000 && w.monitor && w.monitor.name === monitor.name) ids.push(w.id)
        const cur = monitor.activeWorkspace
        if (cur && cur.id > 0 && cur.id < 9000 && ids.indexOf(cur.id) < 0) ids.push(cur.id)
        return ids.sort((a, b) => a - b)
    }

    function addr(a) { return String(a).indexOf("0x") === 0 ? String(a) : "0x" + a }
    function str(s) { return JSON.stringify(String(s)) }
    function desk(call) { Hyprland.dispatch("function() desk." + call + " end") }

    function focusWindow(a) {
        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr(a) + '" })')
        Ui.close()
    }
    function closeWindow(a) { Hyprland.dispatch('hl.dsp.window.close({ window = "address:' + addr(a) + '" })') }
    function goDesktop(id) {
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
        Ui.close()
    }
    function moveWindow(a, id) { Hyprland.dispatch("hl.dsp.window.move({ workspace = " + id + ", follow = false, window = \"address:" + addr(a) + "\" })") }
    function moveToNew(a, monitor) { desk("addWith(" + str("address:" + addr(a)) + ", " + str(monitor) + ")") }
    function addDesktop(monitor) { desk("add(" + str(monitor) + ")") }
    function removeDesktop(id) { desk("remove(" + id + ")") }
    function reorder(from, to) { desk("move(" + from + ", " + to + ")") }
    function assign(cls, id) { desk("assign(" + str(cls) + ", " + (id > 0 ? id : "nil") + ")") }

    function refresh() {
        Hyprland.refreshWorkspaces()
        Hyprland.refreshToplevels()
        Hyprland.refreshMonitors()
    }

    // desktops.lua announces every change to the list with a custom "desktops" event
    Timer { id: refreshT; interval: 60; onTriggered: { root.refresh(); appFile.reload() } }
    Connections {
        target: Hyprland
        function onRawEvent(e) { if (e.name === "custom" && e.data === "desktops") refreshT.restart() }
    }

    FileView {
        id: appFile
        path: Quickshell.env("HOME") + "/.local/state/dotfiles/app-desktops"
        printErrors: false
        onLoaded: {
            const out = {}
            for (const line of text().split("\n")) {
                const p = line.split("\t")
                if (p.length === 2 && Number(p[1]) > 0) out[p[0]] = Number(p[1])
            }
            root.assigned = out
        }
        onLoadFailed: root.assigned = ({})
    }

    Connections {
        target: Ui
        function onOpenChanged() {
            if (Ui.open !== "overview") { root.targetScreen = ""; root.dragOver = 0 }
        }
    }
}
