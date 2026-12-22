pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// The focused window as the menu bar sees it, plus the actions the app menu offers.
Singleton {
    id: root
    property string special: ""
    Connections { target: Hyprland; function onRawEvent(e) { if (e.name === "activespecial") root.special = e.data.split(",")[0] } }
    // activeToplevel is null until the first focus event after the shell starts
    readonly property var focused: Hyprland.activeToplevel || Hyprland.toplevels.values.find(t => t.lastIpcObject && t.lastIpcObject.focusHistoryID === 0) || null
    function onScreen(t) { if (!t) return false; if (t.lastIpcObject && t.lastIpcObject.pinned) return true; const w = t.workspace; return !!w && (w === Hyprland.focusedWorkspace || w.name === root.special) }
    readonly property var top: onScreen(focused) ? focused : null
    readonly property var ipc: top && top.lastIpcObject ? top.lastIpcObject : null
    readonly property bool has: top !== null
    readonly property string cls: (ipc && ipc.class) ? ipc.class : (top && top.wayland ? top.wayland.appId : "")
    readonly property string address: ipc ? (ipc.address || "") : ""
    readonly property bool xwayland: ipc ? !!ipc.xwayland : false
    readonly property int pid: ipc ? (ipc.pid || 0) : 0
    readonly property bool floating: ipc ? !!ipc.floating : false
    readonly property bool fullscreen: ipc ? ipc.fullscreen > 0 : false
    readonly property bool pinned: ipc ? !!ipc.pinned : false
    readonly property int workspaceId: ipc && ipc.workspace ? ipc.workspace.id : 0

    readonly property string appName: {
        if (!has) return "Finder"
        const prof = AppMenus.profile
        if (prof && !prof.generic && prof.name) return prof.name
        if (!cls) return (top && top.title) || "Desktop"
        const ready = DesktopEntries.applications.values.length
        const e = ready > 0 ? DesktopEntries.heuristicLookup(cls) : null
        if (e) return e.name
        const last = cls.split(".").pop()
        return last.charAt(0).toUpperCase() + last.slice(1)
    }

    function dispatch(s) { Hyprland.dispatch(s) }
    function minimize() { moveToScratchpad() }
    function toggleFullscreen() { dispatch('hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "toggle" })') }
    function toggleFloat() { dispatch('hl.dsp.window.float({ action = "toggle" })') }
    function togglePin() { dispatch('hl.dsp.window.pin({ action = "toggle" })') }
    function center() { dispatch("hl.dsp.window.center()") }
    function closeWindow() { dispatch("hl.dsp.window.close()") }
    function moveTo(ws) { dispatch("hl.dsp.window.move({ workspace = " + ws + " })") }
    function moveToScratchpad() { dispatch('hl.dsp.window.move({ workspace = "special:magic" })') }
    function goTo(ws) { dispatch("hl.dsp.focus({ workspace = " + ws + " })") }
    function goRel(dir) { dispatch('hl.dsp.focus({ workspace = "' + dir + '" })') }
    function toggleScratchpad() { dispatch('hl.dsp.workspace.toggle_special("magic")') }

    // Quit: ask every window of this app to close. Force Quit: SIGKILL the process.
    function quit() {
        const c = cls
        for (const t of Hyprland.toplevels.values) {
            const o = t.lastIpcObject
            if (o && o.class === c) dispatch('hl.dsp.window.close({ window = "address:' + (o.address || t.address) + '" })')
        }
    }
    function forceQuit() { if (pid > 0) Quickshell.execDetached(["kill", "-9", String(pid)]) }
}
