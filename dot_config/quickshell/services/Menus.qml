pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Menu bar menus. Real app menus (File, Edit, View...) come from the DBus appmenu, which Qt and KDE apps
// only export on X11 or under KWin. Hyprland has no such protocol, so the bar offers window-manager menus instead.
Singleton {
    id: root

    readonly property var titles: [
        { id: "logo" },
        { id: "app" },
        { id: "window" },
        { id: "go" }
    ]

    function sep() { return { sep: true } }
    function item(label, run, extra) { return Object.assign({ label: label, run: run }, extra || {}) }

    function workspaceIds() {
        const set = {}
        for (const w of Hyprland.workspaces.values) if (w.id > 0) set[w.id] = true
        const f = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
        set[f] = true
        const max = Math.max.apply(null, Object.keys(set).map(Number))
        const out = []
        for (let i = 1; i <= Math.min(10, max + 1); i++) out.push(i)
        return out
    }

    function items(id) {
        if (id === "logo") return logo()
        if (id === "app") return app()
        if (id === "window") return windowMenu()
        if (id === "go") return go()
        return []
    }

    function logo() {
        return [
            item("About This PC", () => Ui.show("about"), { icon: "info" }),
            sep(),
            item("System Settings…", () => Ui.show("control"), { icon: "gear" }),
            item("Wallpaper…", () => Ui.show("wallpaper"), { icon: "image", shortcut: "⌘W" }),
            sep(),
            item("Lock Screen", () => Power.run("lock"), { icon: "lock", shortcut: "⌘L" }),
            item("Sleep", () => Power.run("sleep"), { icon: "moon" }),
            item("Restart…", () => Power.request("reboot"), { icon: "arrow-clockwise" }),
            item("Shut Down…", () => Power.request("shutdown"), { icon: "power" }),
            sep(),
            item("Log Out…", () => Power.request("logout"), { icon: "sign-out" })
        ]
    }

    function app() {
        const n = Win.appName
        if (!Win.has) return [
            item("Notifications", () => Ui.show("notifications"), { icon: "bell", shortcut: "⌘N" }),
            item("Control Center", () => Ui.show("control"), { icon: "sliders-horizontal", shortcut: "⌘C" }),
            item("Change Wallpaper…", () => Ui.show("wallpaper"), { icon: "image", shortcut: "⌘W" })
        ]
        return [
            item("Hide " + n, () => Win.moveToScratchpad(), { shortcut: "⇧⌘S" }),
            item("Show Hidden Windows", () => Win.toggleScratchpad(), { shortcut: "⌘S" }),
            sep(),
            item("Force Quit " + n, () => Win.forceQuit(), { danger: true }),
            item("Quit " + n, () => Win.quit(), { shortcut: "⌘Q" })
        ]
    }

    function windowMenu() {
        const ws = workspaceIds().map(i => item("Workspace " + i, () => Win.moveTo(i), { checked: Win.workspaceId === i, shortcut: "⇧⌘" + (i % 10) }))
        return [
            item("Fullscreen", () => Win.toggleFullscreen(), { checked: Win.fullscreen, shortcut: "⌘F", disabled: !Win.has }),
            item("Floating", () => Win.toggleFloat(), { checked: Win.floating, shortcut: "⇧⌘F", disabled: !Win.has }),
            item("Pin on Top", () => Win.togglePin(), { checked: Win.pinned, disabled: !Win.has }),
            item("Center", () => Win.center(), { disabled: !Win.has || !Win.floating }),
            sep(),
            { label: "Move to Workspace", sub: ws, disabled: !Win.has },
            item("Move to Scratchpad", () => Win.moveToScratchpad(), { shortcut: "⇧⌘S", disabled: !Win.has }),
            sep(),
            item("Close Window", () => Win.closeWindow(), { shortcut: "⌘Q", disabled: !Win.has })
        ]
    }

    function go() {
        const cur = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
        const out = workspaceIds().map(i => item("Workspace " + i, () => Win.goTo(i), { checked: cur === i, shortcut: "⌘" + (i % 10) }))
        out.push(sep())
        out.push(item("Next Workspace", () => Win.goRel("e+1")))
        out.push(item("Previous Workspace", () => Win.goRel("e-1")))
        out.push(sep())
        out.push(item("Scratchpad", () => Win.toggleScratchpad(), { shortcut: "⌘S" }))
        return out
    }
}
