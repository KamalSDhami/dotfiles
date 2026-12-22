pragma Singleton
import QtQuick
import Quickshell

// Which overlay is open. One at a time; opening one closes the other.
// open: "" | "control" | "notifications" | "wallpaper" | "tray" | "menu" | "power"
Singleton {
    id: root
    property string open: ""
    property string menu: ""
    property string ccPage: ""
    property real menuX: 0
    property var batteryButton: null
    property var trayItem: null
    property real trayRight: 0

    // panels on the right edge: toasts wait until they close so they never cover them
    readonly property bool holdToasts: open !== "" && open !== "menu"

    function toggle(name) { if (name === "control") ccPage = ""; open = open === name ? "" : name }
    function show(name) { if (name === "control") ccPage = ""; open = name }
    function showControl(page) {
        if (open === "control" && ccPage === page) { close(); return }
        ccPage = page
        open = "control"
    }
    function batteryAnchor() {
        if (!batteryButton) return -1
        const p = batteryButton.mapToItem(null, batteryButton.width / 2, 0)
        return p ? p.x : -1
    }
    function toggleBattery() { open = open === "battery" ? "" : "battery" }
    function close() { open = ""; menu = ""; trayItem = null }
    function openTray(item, right) { trayItem = item; trayRight = right; open = "tray" }
    function toggleMenu(id, x) {
        if (open === "menu" && menu === id) { close(); return }
        menu = id; menuX = x; open = "menu"
    }
    // hovering another menu title while a menu is open switches to it, like the macOS menu bar
    function switchMenu(id, x) { if (open === "menu" && menu !== id) { menu = id; menuX = x } }
}
