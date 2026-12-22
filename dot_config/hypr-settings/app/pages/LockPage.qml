import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    id: page
    function label(s) {
        if (s === 0) return "Never"
        if (s < 60) return s + " seconds"
        const m = s / 60
        return m >= 60 ? (m / 60) + (m === 60 ? " hour" : " hours") : Number(m.toFixed(1)) + (m === 1 ? " minute" : " minutes")
    }
    readonly property var times: [0, 60, 120, 150, 180, 300, 330, 600, 900, 1800, 3600].map(s => ({ id: s, label: label(s) }))
    function options(key) {
        const v = Store.get(key, 0)
        return times.some(t => t.id === v) ? times : times.concat([{ id: v, label: label(v) }]).sort((a, b) => a.id - b.id)
    }

    Group {
        title: "When idle"
        footer: "Sleep happens only on battery. Keep Awake pauses all of these."
        Repeater {
            model: [
                { key: "idle.dim", label: "Dim the display after" }, { key: "idle.lock", label: "Lock after" },
                { key: "idle.screen_off", label: "Turn the display off after" }, { key: "idle.suspend", label: "Sleep on battery after" }
            ]
            delegate: KeySelect {
                required property var modelData
                key: modelData.key
                label: modelData.label
                options: page.options(modelData.key)
            }
        }
    }
    Group {
        SettingRow {
            label: "Lock screen"
            detail: "SUPER + L"
            icon: "lock"
            Btn { text: "Lock Now"; onClicked: Quickshell.execDetached(["loginctl", "lock-session"]) }
        }
    }
    ResetRow { sections: ["idle"] }
}
