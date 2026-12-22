pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Menu bar menus. Hyprland has no appmenu protocol, so File/Edit/View... come from per-app profiles
// (see AppMenus.qml and appmenus/README.md); logo, app and window-manager menus are built in.
Singleton {
    id: root

    // Bar titles: logo, the bold app menu, then the focused app's profile menus (File, Edit, View...).
    // With nothing focused the bar uses the desktop (Finder) profile.
    readonly property var titles: {
        const out = [{ id: "logo" }, { id: "app" }]
        const menus = AppMenus.profile.menus || []
        for (let i = 0; i < menus.length; i++) out.push({ id: "m" + i, text: menus[i].title || "" })
        return out
    }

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
        if (id === "go") return go()
        if (id === "window") return windowMenu()
        if (id.charAt(0) === "m") return profileMenu(parseInt(id.slice(1)))
        return []
    }

    // ---- profile menus (appmenus/<class>.json) ----
    function expand(list) {
        const out = []
        for (const it of list || []) {
            if (it === "-" || it.sep) { out.push(sep()); continue }
            if (it.builtin === "window") { for (const w of windowMenu()) out.push(w); continue }
            if (it.builtin === "go") { for (const g of go()) out.push(g); continue }
            if (!it.label) continue
            const e = { label: it.label, disabled: !!it.disabled, checked: !!it.checked, danger: !!it.danger }
            e.shortcut = it.hint !== undefined ? it.hint : AppMenus.hintFor(it.keys || it.keysHint)
            if (it.sub) e.sub = expand(it.sub)
            else e.run = () => AppMenus.act(it)
            out.push(e)
        }
        return tidy(out)
    }
    // no leading, trailing or doubled separators
    function tidy(list) {
        const out = []
        for (const it of list) {
            if (it.sep && (out.length === 0 || out[out.length - 1].sep)) continue
            out.push(it)
        }
        while (out.length && out[out.length - 1].sep) out.pop()
        return out
    }
    function profileMenu(i) {
        const menus = AppMenus.profile.menus || []
        return menus[i] ? expand(menus[i].items) : []
    }

    function logo() {
        return [
            item("About This PC", () => Ui.show("about"), { icon: "info" }),
            sep(),
            item("System Settings…", () => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/hypr-settings", "open"]), { icon: "gear" }),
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

    function profileAction(key) {
        const p = AppMenus.profile
        return p && !p.generic && p[key] ? p[key] : null
    }

    function aboutApp() {
        const a = profileAction("about")
        if (a) { AppMenus.act(a); return }
        const e = DesktopEntries.heuristicLookup(Win.cls)
        const body = (e && e.comment ? e.comment + "\n" : "") + Win.cls
        Quickshell.execDetached(["notify-send", "-a", "About", "-i", e && e.icon ? e.icon : "dialog-information", Win.appName, body])
    }

    function app() {
        const n = Win.appName
        if (!Win.has) return [
            item("Settings…", () => Ui.show("control")),
            sep(),
            item("Notification Center", () => Ui.show("notifications"), { shortcut: "⌘N" }),
            item("Control Center", () => Ui.show("control"), { shortcut: "⌘C" }),
            item("Change Wallpaper…", () => Ui.show("wallpaper"), { shortcut: "⌘W" }),
            sep(),
            item("Show Hidden Windows", () => Win.toggleScratchpad(), { shortcut: "⌘S" })
        ]
        const out = [item("About " + n, () => aboutApp())]
        const prefs = profileAction("settings")
        if (prefs) out.push(item("Settings…", () => AppMenus.act(prefs), { shortcut: prefs.keys ? AppMenus.hintFor(prefs.keys) : "" }))
        out.push(sep())
        out.push(item("Hide " + n, () => Win.moveToScratchpad(), { shortcut: "⇧⌘S" }))
        out.push(item("Show Hidden Windows", () => Win.toggleScratchpad(), { shortcut: "⌘S" }))
        out.push(sep())
        out.push(item("Force Quit " + n, () => Win.forceQuit(), { danger: true }))
        out.push(item("Quit " + n, () => Win.quit(), { shortcut: "⌘Q" }))
        return out
    }

    function windowMenu() {
        const ws = workspaceIds().map(i => item("Workspace " + i, () => Win.moveTo(i), { checked: Win.workspaceId === i, shortcut: "⇧⌘" + (i % 10) }))
        return [
            item("Minimize", () => Win.minimize(), { disabled: !Win.has }),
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
