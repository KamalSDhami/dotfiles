pragma Singleton
import QtQuick
import Quickshell

// Session actions. Destructive ones go through the power overlay's confirm step.
Singleton {
    id: root
    // set from IPC for tests: log the command instead of running it
    property bool dryRun: false
    property string pending: ""

    readonly property var actions: [
        { id: "lock", label: "Lock", icon: "lock", confirm: false, cmd: ["sh", "-c", "pidof hyprlock || hyprlock"] },
        { id: "sleep", label: "Sleep", icon: "moon", confirm: false, cmd: ["systemctl", "suspend"] },
        { id: "reboot", label: "Restart", icon: "arrow-clockwise", confirm: true, cmd: ["systemctl", "reboot"], ask: "Restart now?", verb: "Restart" },
        { id: "shutdown", label: "Shut Down", icon: "power", confirm: true, cmd: ["systemctl", "poweroff"], ask: "Shut down now?", verb: "Shut Down" },
        { id: "logout", label: "Log Out", icon: "sign-out", confirm: true, cmd: ["uwsm", "stop"], ask: "Log out now?", verb: "Log Out" }
    ]

    function find(id) { return actions.find(a => a.id === id) }

    function run(id) {
        const a = find(id)
        if (!a) return
        Ui.close()
        pending = ""
        if (dryRun) { console.log("power(dry): " + a.cmd.join(" ")); return }
        Quickshell.execDetached(a.cmd)
    }

    // from the logo menu: open the overlay already on the confirm step
    function request(id) {
        const a = find(id)
        if (!a) return
        if (!a.confirm) { run(id); return }
        pending = id
        Ui.show("power")
    }
    function openMenu() { pending = ""; Ui.show("power") }
}
