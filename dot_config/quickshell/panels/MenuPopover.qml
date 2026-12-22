import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

// Drop-down for the menu bar titles (logo, app, Window, Go). Hovering another title while it is open switches.
PanelOverlay {
    id: win
    name: "menu"
    fromLeft: true
    quick: true
    topGap: 2
    panelX: Ui.menuX
    panelWidth: list.implicitWidth
    panelHeight: list.implicitHeight

    readonly property var order: Menus.titles.map(t => t.id)
    onActiveChanged: if (active) { Hyprland.refreshToplevels(); AppMenus.reload(); list.cursor = -1; list.subIndex = -1 }

    Connections {
        target: Menus
        function onTitlesChanged() { if (Ui.open === "menu" && win.order.indexOf(Ui.menu) < 0) Ui.close() }
    }

    function shift(dir) {
        const i = order.indexOf(Ui.menu)
        const next = order[(i + dir + order.length) % order.length]
        Ui.menu = next
    }

    onKeyPressed: e => {
        if (e.key === Qt.Key_Down) list.move(1)
        else if (e.key === Qt.Key_Up) list.move(-1)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) list.activateCursor()
        else if (e.key === Qt.Key_Right) { if (list.cursor >= 0 && list.model[list.cursor].sub) list.activateCursor(); else shift(1) }
        else if (e.key === Qt.Key_Left) { if (list.subIndex >= 0) list.subIndex = -1; else shift(-1) }
        else return
        e.accepted = true
    }

    MenuList {
        id: list
        width: parent.width
        height: parent.height
        model: win.active || win.reveal > 0.01 ? Menus.items(Ui.menu) : []
        onActivated: item => { Ui.close(); if (item.run) item.run() }
    }
}
