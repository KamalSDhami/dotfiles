import QtQuick
import "../common"
import "../ui"

// What the menu bar shows and in what order. bar/*.qml reads the same store through Theme.bar.
Page {
    id: page
    readonly property var info: ({
        tray: { title: "App tray icons", icon: "app-window" },
        spotlight: { title: "Spotlight", icon: "magnifying-glass" },
        wifi: { title: "Wi-Fi", icon: "wifi-high" },
        bluetooth: { title: "Bluetooth", icon: "bluetooth", note: "Shows while Bluetooth is on" },
        sound: { title: "Sound", icon: "speaker-high" },
        keepawake: { title: "Keep Awake", icon: "coffee", note: "Shows while Keep Awake is on" },
        battery: { title: "Battery", icon: "battery-high" },
        control: { title: "Control Center", icon: "control-center", fixed: true },
        clock: { title: "Clock", icon: "watch", fixed: true }
    })
    readonly property var all: Object.keys(info)
    readonly property var order: {
        const saved = (Store.get("bar.order", all) || []).filter(id => all.indexOf(id) >= 0)
        return saved.concat(all.filter(id => saved.indexOf(id) < 0))
    }
    readonly property var hidden: Store.get("bar.hidden", []) || []

    function move(id, step) {
        const next = order.slice()
        const i = next.indexOf(id), j = i + step
        if (i < 0 || j < 0 || j >= next.length) return
        next[i] = next[j]
        next[j] = id
        Store.set("bar.order", next)
    }
    function show(id, on) {
        Store.set("bar.hidden", on ? hidden.filter(h => h !== id) : hidden.concat(id))
    }

    Group {
        title: "Menu Bar"
        KeySelect {
            key: "bar.autohide"
            label: "Hide the menu bar"
            options: [{ id: false, label: "In full screen only" }, { id: true, label: "Always" }]
        }
        KeyToggle { key: "bar.background"; label: "Menu bar background"; detail: "Off leaves the items floating on the wallpaper" }
        KeyToggle { key: "bar.appMenus"; label: "App menus"; detail: "File, Edit, View and the rest beside the app name" }
        KeyToggle { key: "bar.workspaces"; label: "Desktop dots" }
    }

    Group {
        title: "Items on the right"
        footer: "Top of this list is leftmost in the bar."
        Repeater {
            model: page.order
            delegate: SettingRow {
                id: item
                required property string modelData
                required property int index
                readonly property var meta: page.info[modelData]
                readonly property bool shownItem: page.hidden.indexOf(modelData) < 0
                icon: meta.icon
                label: meta.title
                detail: meta.fixed ? "Always shown" : (meta.note || "")
                Arrow { glyph: "caret-down"; flip: true; active: item.index > 0; onClicked: page.move(item.modelData, -1) }
                Arrow { glyph: "caret-down"; active: item.index < page.order.length - 1; onClicked: page.move(item.modelData, 1) }
                Toggle {
                    opacity: item.meta.fixed ? 0.35 : 1
                    enabled: !item.meta.fixed
                    checked: item.shownItem
                    onToggled: page.show(item.modelData, !item.shownItem)
                }
            }
        }
    }

    Group {
        title: "Clock and battery"
        KeyToggle { key: "bar.clockDate"; label: "Show the date" }
        KeyToggle { key: "bar.clock24"; label: "24-hour time" }
        KeyToggle { key: "bar.clockSeconds"; label: "Show seconds" }
        KeyToggle { key: "bar.batteryPercent"; label: "Battery percentage" }
    }

    ResetRow { sections: ["bar"] }

    component Arrow: Pressable {
        property string glyph
        property bool flip: false
        property bool active: true
        width: 24
        height: 24
        enabled: active
        opacity: active ? 1 : 0.3
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        Rectangle { anchors.fill: parent; radius: 12; color: parent.hovered ? Theme.hoverFill : "transparent" }
        Icon { anchors.centerIn: parent; name: parent.glyph; size: 13; bold: true; rotation: parent.flip ? 180 : 0 }
    }
}
