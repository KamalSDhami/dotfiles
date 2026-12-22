import QtQuick
import Quickshell
import "../common"

// Context menu: right-click a widget (size, remove) or the empty desktop.
Glass {
    id: menu
    readonly property var target: Store.menu && Store.menu.uid ? Store.get(Store.menu.uid) : null
    readonly property var rows: {
        const out = []
        const t = target
        if (t) {
            const names = { s: "Small", m: "Medium", l: "Large" }
            for (const s of Store.info(t.type).sizes) out.push({ label: names[s], size: s, checked: t.size === s })
            out.push({ sep: true })
            out.push({ label: "Remove Widget", act: "remove" })
        }
        out.push(Store.editing ? { label: "Done Editing", act: "done" } : { label: "Edit Widgets…", act: "edit" })
        if (!t) out.push({ label: "Change Wallpaper…", act: "wallpaper" })
        return out
    }

    function run(r) {
        const uid = Store.menu.uid
        Store.menu = null
        if (r.size) Store.resize(uid, r.size)
        else if (r.act === "remove") Store.remove(uid)
        else if (r.act === "edit") Store.editing = true
        else if (r.act === "done") Store.editing = false
        else if (r.act === "wallpaper") Quickshell.execDetached(["qs", "ipc", "call", "wallpaper", "open"])
    }

    width: 196
    height: column.height + 10
    radius: Theme.radiusMenu
    // sits over other widgets inside one surface, where the compositor blur cannot help
    fill: Theme.alpha(Theme.glassBase, 0.94)
    elevation: 1
    z: 30

    // swallow clicks on the padding and separators
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

    Column {
        id: column
        x: 5; y: 5
        width: parent.width - 10
        Repeater {
            model: menu.rows
            Item {
                id: row
                required property var modelData
                width: column.width
                height: modelData.sep ? 11 : 26
                Rectangle { visible: !!row.modelData.sep; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.hairlineStrong }
                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusMenuRow
                    visible: !row.modelData.sep && area.containsMouse
                    color: Theme.accent
                }
                Icon { x: 6; anchors.verticalCenter: parent.verticalCenter; visible: !!row.modelData.checked; name: "check"; bold: true; size: 12 }
                Label { x: 24; height: parent.height; text: row.modelData.label || "" }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !row.modelData.sep
                    onClicked: menu.run(row.modelData)
                }
            }
        }
    }
}
