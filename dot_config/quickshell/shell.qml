import Quickshell
import Quickshell.Io
import QtQuick
import "bar"
import "panels"
import "services"

// macOS-style shell: top bar, Control Center, notification daemon + Notification Center,
// wallpaper picker. Colours come from matugen (colors.json), see common/Theme.qml.
ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            required property var modelData
            Bar { screen: modelData }
            ControlCenter { screen: modelData }
            NotificationCenter { screen: modelData }
            TrayMenu { screen: modelData }
            Toasts { screen: modelData }
            WallpaperPicker { screen: modelData }
        }
    }

    IpcHandler {
        target: "control"
        function toggle(): void { Ui.toggle("control") }
        function open(): void { Ui.show("control") }
        function close(): void { Ui.close() }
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
}
