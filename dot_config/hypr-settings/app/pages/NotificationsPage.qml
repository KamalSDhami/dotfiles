import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

// Focus, history and Keep Awake belong to the running shell; this page talks to it over IPC.
Page {
    id: page
    readonly property var shell: ["qs", "-p", Quickshell.env("HOME") + "/.config/quickshell", "ipc", "call"]
    property bool dnd: false
    property bool awake: false
    function call(args) { run.command = shell.concat(args); run.running = true }

    FileView {
        path: Theme.home + "/.local/state/dotfiles/notifications.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { page.dnd = !!JSON.parse(text()).dnd } catch (e) {} }
    }
    Process {
        id: state
        running: true
        command: page.shell.concat(["keepawake", "state"])
        stdout: StdioCollector { onStreamFinished: page.awake = text.trim() === "on" }
    }
    Process { id: run; onExited: state.running = true }

    Group {
        title: "Focus"
        SettingRow {
            label: "Do Not Disturb"
            detail: "Notifications go to history without a popup"
            icon: "moon"
            iconOn: page.dnd
            Toggle { checked: page.dnd; onToggled: { page.dnd = !checked; page.call(["notifications", "dnd"]) } }
        }
        SettingRow {
            label: "Keep Awake"
            detail: "No dim, lock or sleep until you turn it off"
            icon: "coffee"
            iconOn: page.awake
            Toggle { checked: page.awake; onToggled: { page.awake = !checked; page.call(["keepawake", "toggle"]) } }
        }
    }
    Group {
        title: "Notifications"
        SettingRow {
            label: "Notification history"
            Btn { text: "Open"; onClicked: page.call(["notifications", "open"]) }
            Btn { text: "Clear All"; danger: true; onClicked: page.call(["notifications", "clear"]) }
        }
    }
}
