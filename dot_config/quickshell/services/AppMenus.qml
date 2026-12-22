pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Per-app menu profiles (appmenus/<window class>.json), the emulation of a macOS menu bar.
// Hyprland has no appmenu protocol, so an item either sends the app's real keyboard shortcut to
// the focused window (hyprland send_shortcut, only when the item is clicked) or runs a command.
// Profiles are cached in memory, so a focus change swaps the menus with no file access.
Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/.config/quickshell/appmenus"
    property var profiles: ({})
    readonly property var profile: {
        if (!Win.has) return lookup("_desktop")
        const base = lookup(Win.cls)
        if (!real || !Win.xwayland || real.pid !== Win.pid || !real.menus || real.menus.length === 0) return base
        const menus = real.menus.slice()
        if (!menus.some(m => m.title === "Window")) menus.push({ title: "Window", items: [{ builtin: "window" }] })
        return { generic: false, real: true, name: base.name, menus: menus }
    }
    readonly property bool isGeneric: !!profile && !!profile.generic

    // ---- real menus: XWayland apps export a dbusmenu; scripts/appmenu-bridge.py is the registrar and reads it ----
    property var real: null
    function refreshReal() { if (Win.has && Win.xwayland && Win.pid > 0) bridge.write("layout " + Win.pid + "\n") }
    Connections {
        target: Win
        function onPidChanged() { root.refreshReal() }
        function onClsChanged() { root.reload() }
    }
    Process {
        id: bridge
        running: true
        stdinEnabled: true
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/scripts/appmenu-bridge.py"]
        stdout: SplitParser {
            onRead: line => {
                try { root.real = JSON.parse(line) } catch (e) { console.warn("appmenu-bridge: " + e) }
            }
        }
        onExited: restartBridge.start()
    }
    Timer { id: restartBridge; interval: 5000; onTriggered: bridge.running = true }

    function lookup(cls) {
        const key = (cls || "").toLowerCase()
        const p = profiles[key] || profiles["_generic"]
        return p ? Object.assign({ generic: !profiles[key] }, p) : { generic: true, menus: [] }
    }

    function reload() {
        if (!loader.running) loader.running = true; else loader.again = true
        refreshReal()
    }
    Component.onCompleted: reload()

    Process {
        id: loader
        property bool again: false
        command: ["sh", "-c", 'cd "$1" 2>/dev/null || exit 0; for f in *.json; do [ -f "$f" ] || continue; printf "%s\\t" "${f%.json}"; tr -d "\\n" < "$f"; printf "\\n"; done', "sh", root.dir]
        stdout: StdioCollector {
            onStreamFinished: {
                const next = {}
                for (const line of text.split("\n")) {
                    const t = line.indexOf("\t")
                    if (t < 0) continue
                    const name = line.slice(0, t)
                    try {
                        const p = JSON.parse(line.slice(t + 1))
                        next[name.toLowerCase()] = p
                        for (const alias of p.match || []) next[String(alias).toLowerCase()] = p
                    } catch (e) { console.warn("appmenus/" + name + ".json: " + e) }
                }
                if (JSON.stringify(next) !== JSON.stringify(root.profiles)) root.profiles = next
            }
        }
        onExited: if (again) { again = false; running = true }
    }

    // ---- shortcut hints, macOS glyphs of the real keys: CTRL+SHIFT+T -> ⌃⇧T ----
    readonly property var modGlyph: ({ CTRL: "⌃", CONTROL: "⌃", ALT: "⌥", SHIFT: "⇧", SUPER: "⌘", META: "⌘", WIN: "⌘" })
    readonly property var keyGlyph: ({
        comma: ",", period: ".", slash: "/", backslash: "\\", minus: "−", plus: "+", equal: "=", semicolon: ";", apostrophe: "'",
        bracketleft: "[", bracketright: "]", grave: "`", space: "Space", Return: "↩", Enter: "↩", Tab: "⇥", Escape: "⎋",
        BackSpace: "⌫", Delete: "⌦", Left: "←", Right: "→", Up: "↑", Down: "↓", Home: "↖", End: "↘",
        Page_Up: "⇞", Page_Down: "⇟", Prior: "⇞", Next: "⇟", Insert: "Ins"
    })
    function parseKeys(keys) {
        const parts = String(keys).split("+").map(s => s.trim()).filter(s => s.length)
        const key = parts.pop() || ""
        const mods = parts.map(m => m.toUpperCase())
        return { mods: mods, key: key }
    }
    function hintFor(keys) {
        if (!keys) return ""
        const k = parseKeys(keys)
        let glyphs = ""
        for (const m of ["CTRL", "CONTROL", "ALT", "SHIFT", "SUPER", "META", "WIN"])
            if (k.mods.indexOf(m) >= 0) glyphs += modGlyph[m]
        const g = keyGlyph[k.key] || (k.key.length === 1 ? k.key.toUpperCase() : k.key)
        return glyphs + g
    }

    // ---- actions ----
    property var pendingKeys: null
    Timer {
        id: sendTimer
        interval: 90
        onTriggered: {
            const p = root.pendingKeys
            root.pendingKeys = null
            if (!p) return
            Hyprland.dispatch('hl.dsp.send_shortcut({ mods = "' + p.mods + '", key = "' + p.key + '", window = "address:' + p.address + '" })')
        }
    }
    function sendKeys(keys) {
        const k = parseKeys(keys)
        if (!Win.has || !Win.address || !/^[A-Za-z0-9_]+$/.test(k.key)) return
        const mods = k.mods.filter(m => /^[A-Z]+$/.test(m)).join("_")
        pendingKeys = { mods: mods, key: k.key, address: Win.address }
        sendTimer.restart()
    }
    function runCommand(c) {
        if (Array.isArray(c)) Quickshell.execDetached(c)
        else if (c) Quickshell.execDetached(["sh", "-c", String(c)])
    }
    function act(it) {
        if (it.event !== undefined) bridge.write("event " + Win.pid + " " + it.event + "\n")
        else if (it.keys) sendKeys(it.keys)
        else if (it.run) runCommand(it.run)
        else if (it.dispatch) Hyprland.dispatch(it.dispatch)
    }
}
