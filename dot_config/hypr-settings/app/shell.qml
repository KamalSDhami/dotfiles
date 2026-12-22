//@ pragma AppId org.kairav.Settings
// The Settings app. Start it with: hypr-settings open [page]
import QtQuick
import Quickshell
import Quickshell.Io
import "ui"

ShellRoot {
    FloatingWindow {
        id: win
        title: "Settings"
        implicitWidth: 900
        implicitHeight: 660
        minimumSize: Qt.size(720, 480)
        color: "transparent"
        onVisibleChanged: if (!visible) Qt.quit()

        SettingsView {
            anchors.fill: parent
            onCloseRequested: Qt.quit()
        }
    }

    IpcHandler {
        target: "settings"
        function open(page: string): void { if (page) Nav.go(page) }
        function page(): string { return Nav.page }
        function quit(): void { Qt.quit() }
    }

    Component.onCompleted: {
        const p = Quickshell.env("SETTINGS_PAGE")
        if (p && Nav.has(p)) Nav.page = p
    }
}
