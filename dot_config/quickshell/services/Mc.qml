pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"

// Mission Control state and the Hyprland actions behind it. The window is overview/Overview.qml.
Singleton {
    id: root

    // "" = open on the focused monitor; a name = open on that monitor (qs ipc call overview openOn <name>)
    property string targetScreen: ""
    // desktops added with "+" that have no window yet: Hyprland only keeps a workspace alive while it has windows or is shown
    property var ghosts: []
    // desktop thumbnail under a window being dragged (workspace id), 0 = none
    property int dragOver: 0

    function show() { Ui.show("overview") }
    function showOn(name) { targetScreen = name; Ui.show("overview") }
    function hide() { Ui.close() }
    function toggle() { if (Ui.open === "overview") Ui.close(); else Ui.show("overview") }

    function addr(a) { return String(a).indexOf("0x") === 0 ? String(a) : "0x" + a }

    function focusWindow(a) {
        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr(a) + '" })')
        Ui.close()
    }
    function goDesktop(id) {
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
        Ui.close()
    }
    function moveWindow(a, id) {
        Hyprland.dispatch("hl.dsp.window.move({ workspace = " + id + ", follow = false, window = \"address:" + addr(a) + "\" })")
        ghosts = ghosts.filter(g => g !== id)
        Hyprland.refreshToplevels()
        Hyprland.refreshWorkspaces()
    }
    function addDesktop(used) {
        let id = 1
        while (used.indexOf(id) >= 0) id++
        ghosts = ghosts.concat([id])
    }
    function removeDesktop(id, active, fallback) {
        ghosts = ghosts.filter(g => g !== id)
        if (active && fallback > 0) Hyprland.dispatch("hl.dsp.focus({ workspace = " + fallback + " })")
        Hyprland.refreshWorkspaces()
    }

    Connections {
        target: Ui
        function onOpenChanged() {
            if (Ui.open !== "overview") { root.targetScreen = ""; root.dragOver = 0 }
        }
    }
}
