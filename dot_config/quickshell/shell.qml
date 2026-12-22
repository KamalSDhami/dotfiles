import Quickshell
import Quickshell.Io
import QtQuick
import "bar"
import "clipboard"
import "overview"
import "panels"
import "services"
import "widgets"

// macOS-style shell: top bar, Control Center, notification daemon + Notification Center,
// wallpaper picker. Colours come from matugen (colors.json), see common/Theme.qml.
ShellRoot {
    Clipboard {}
    IdleGuard {}
    Widgets {}

    Variants {
        model: Quickshell.screens
        Scope {
            required property var modelData
            Bar { screen: modelData }
            ControlCenter { screen: modelData }
            BatteryMenu { screen: modelData }
            NotificationCenter { screen: modelData }
            MenuPopover { screen: modelData }
            TrayMenu { screen: modelData }
            Toasts { screen: modelData }
            WallpaperPicker { screen: modelData }
            PowerMenu { screen: modelData }
            AboutPanel { screen: modelData }
            OsdPanel { screen: modelData }
            Overview { screen: modelData }
        }
    }

    IpcHandler {
        target: "control"
        function toggle(): void { Ui.toggle("control") }
        function open(): void { Ui.show("control") }
        function close(): void { Ui.close() }
        function page(name: string): void { Ui.ccPage = name; Ui.open = "control" }
    }
    IpcHandler {
        target: "power"
        function toggle(): void { if (Ui.open === "power") Ui.close(); else Power.openMenu() }
        function open(): void { Power.openMenu() }
        function close(): void { Ui.close() }
        function dry(on: bool): void { Power.dryRun = on }
        function confirm(id: string): void { Power.request(id) }
    }
    IpcHandler {
        target: "menu"
        function open(id: string): void { Ui.toggleMenu(id, id === "logo" ? 6 : id === "app" ? 40 : 160) }
        function list(): string { return JSON.stringify(Menus.titles) }
        function close(): void { Ui.close() }
    }
    IpcHandler {
        target: "battery"
        function toggle(): void { Ui.toggleBattery() }
        function close(): void { Ui.close() }
    }
    IpcHandler {
        target: "keepawake"
        function toggle(): void { KeepAwake.toggle() }
        function on(): void { KeepAwake.on = true }
        function off(): void { KeepAwake.on = false }
        function state(): string { return KeepAwake.on ? "on" : "off" }
    }
    IpcHandler {
        target: "about"
        function toggle(): void { Ui.toggle("about") }
    }
    IpcHandler {
        target: "notifications"
        function toggle(): void { Ui.toggle("notifications") }
        function open(): void { Ui.show("notifications") }
        function close(): void { Ui.close() }
        function clear(): void { Notifs.clearAll() }
        function dnd(): void { Notifs.toggleDnd() }
    }
    IpcHandler {
        target: "wallpaper"
        function toggle(): void { Ui.toggle("wallpaper") }
        function open(): void { Ui.show("wallpaper") }
        function close(): void { Ui.close() }
    }
    IpcHandler {
        target: "overview"
        function toggle(): void { Mc.toggle() }
        function open(): void { Mc.show() }
        function openOn(screen: string): void { Mc.showOn(screen) }
        function close(): void { Mc.hide() }
    }
}
