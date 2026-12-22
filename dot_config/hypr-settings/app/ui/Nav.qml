pragma Singleton
import QtQuick
import Quickshell

// Which page is shown, the back/forward history, the sidebar list and the search index.
Singleton {
    id: root

    readonly property var pages: [
        { id: "wifi", title: "Wi-Fi", icon: "wifi-high", group: 0 },
        { id: "bluetooth", title: "Bluetooth", icon: "bluetooth", group: 0 },
        { id: "appearance", title: "Appearance", icon: "circle-half", group: 1 },
        { id: "desktop", title: "Desktop & Windows", icon: "squares-four", group: 1 },
        { id: "displays", title: "Displays", icon: "monitor", group: 1 },
        { id: "wallpaper", title: "Wallpaper", icon: "image", group: 1 },
        { id: "menubar", title: "Menu Bar", icon: "list-bullets", group: 1 },
        { id: "sound", title: "Sound", icon: "speaker-high", group: 2 },
        { id: "notifications", title: "Notifications & Focus", icon: "bell", group: 2 },
        { id: "lock", title: "Lock Screen", icon: "lock", group: 2 },
        { id: "battery", title: "Battery", icon: "battery-high", group: 2 },
        { id: "input", title: "Keyboard & Touchpad", icon: "keyboard", group: 2 },
        { id: "about", title: "About", icon: "info", group: 3 }
    ]

    // one line per setting: page, title, extra words
    readonly property var index: [
        ["wifi", "Wi-Fi on or off", "wireless internet network radio"], ["wifi", "Known networks", "saved forget password"],
        ["wifi", "Join a hidden network", "other ssid add"], ["wifi", "Network details", "ip router dns mac address auto-join"],
        ["bluetooth", "Bluetooth on or off", ""], ["bluetooth", "Pair a device", "scan add headphones mouse keyboard forget connect"],
        ["appearance", "Light or dark mode", "theme"], ["appearance", "Accent color", "colour highlight"], ["appearance", "Color style", "matugen scheme variant contrast"],
        ["appearance", "Blur", "glass transparency strength"], ["appearance", "Reduce motion", "animation accessibility"], ["appearance", "Reduce transparency", "solid accessibility"],
        ["desktop", "Window gaps", "spacing inner outer"], ["desktop", "Border and corner radius", "rounding"], ["desktop", "Window shadows", ""],
        ["desktop", "Dim inactive windows", "opacity"], ["desktop", "Animations", "speed style popin slide desktop switch"],
        ["displays", "Resolution and refresh rate", "screen monitor hz"], ["displays", "Scale", "size zoom"], ["displays", "Arrange displays", "external monitor position"], ["displays", "Night light", "warm blue schedule night shift"],
        ["wallpaper", "Change wallpaper", "background picture mood random"],
        ["menubar", "Show or hide menu bar items", "top bar icons tray spotlight battery"], ["menubar", "Reorder menu bar items", "arrange move"],
        ["menubar", "Hide the menu bar", "autohide"], ["menubar", "Clock style", "24 hour date seconds"], ["menubar", "Battery percentage", ""],
        ["sound", "Output volume", "speaker headphones device"], ["sound", "Microphone", "input device"],
        ["notifications", "Do Not Disturb", "focus silence"], ["notifications", "Keep Awake", "idle inhibit caffeine"], ["notifications", "Clear notification history", ""],
        ["lock", "Lock and sleep timers", "idle dim screen off suspend timeout"], ["lock", "Lock now", ""],
        ["battery", "Power mode", "saver balanced performance"], ["battery", "Battery health", "charge"],
        ["input", "Key repeat", "delay rate keyboard"], ["input", "Keyboard layout", "language"], ["input", "Natural scrolling", "touchpad"], ["input", "Tap to click", "touchpad"], ["input", "Pointer speed", "sensitivity mouse"],
        ["about", "About this computer", "memory processor storage version kernel"]
    ]

    property string page: "wifi"
    property var back: []
    property var forward: []

    function page_(id) { return pages.find(p => p.id === id) }
    function has(id) { return !!page_(id) }
    function go(id) {
        if (!has(id) || id === page) return
        back = back.concat(page)
        forward = []
        page = id
    }
    function goBack() {
        if (!back.length) return
        forward = forward.concat(page)
        page = back[back.length - 1]
        back = back.slice(0, -1)
    }
    function goForward() {
        if (!forward.length) return
        back = back.concat(page)
        page = forward[forward.length - 1]
        forward = forward.slice(0, -1)
    }
    function search(q) {
        const words = q.toLowerCase().split(/\s+/).filter(w => w)
        const out = []
        for (const e of index) {
            const p = page_(e[0])
            const hay = (e[1] + " " + e[2] + " " + p.title).toLowerCase()
            if (words.every(w => hay.indexOf(w) >= 0)) out.push({ page: p.id, title: e[1], where: p.title, icon: p.icon })
        }
        return out
    }
}
