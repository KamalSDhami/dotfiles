import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"

// One full-screen surface per monitor, below every window. Edit mode lifts it to the overlay layer.
PanelWindow {
    id: win
    property bool noKeyboard: false

    // 0 = empty desktop, 1 = only floating windows (dim), 2 = covered by a tiled or fullscreen window
    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property int occupancy: {
        const m = monitor
        if (!m || !m.activeWorkspace) return 0
        const special = m.lastIpcObject && m.lastIpcObject.specialWorkspace
        let level = special && special.name ? 1 : 0
        for (const t of m.activeWorkspace.toplevels.values) {
            const o = t.lastIpcObject
            if (!o || !o.floating || o.fullscreen) return 2
            level = 1
        }
        return level
    }
    readonly property bool live: Store.editing || occupancy < 2
    property real dim: Store.editing || occupancy === 0 ? 0 : 1
    Behavior on dim { NumberAnimation { duration: Theme.reduceMotion ? 0 : 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    // where a dragged widget would land: { col, row, size, ok }
    property var ghost: null
    readonly property real pitchX: (width - 2 * Store.margin + Store.gap) / Store.cols
    readonly property real pitchY: (height - 2 * Store.margin + Store.gap) / Store.rows
    // cell edges are rounded one by one, so the last column and row end exactly on the margin
    function colX(c) { return Math.round(Store.margin + c * pitchX) }
    function rowY(r) { return Math.round(Store.margin + r * pitchY) }
    function spanW(c, n) { return colX(c + n) - Store.gap - colX(c) }
    function spanH(r, n) { return rowY(r + n) - Store.gap - rowY(r) }

    // the gallery takes the edge (bottom, else top) where it hides less widget area
    property bool galleryTop: false
    function hiddenBy(top) {
        const gx = (width - gallery.width) / 2, gy = top ? 14 : height - gallery.height - 14
        let area = 0
        for (let i = 0; i < Store.items.count; i++) {
            const o = Store.items.get(i), s = Store.spans[o.size]
            const w = Math.min(gx + gallery.width, colX(o.col) + spanW(o.col, s[0])) - Math.max(gx, colX(o.col))
            const h = Math.min(gy + gallery.height, rowY(o.row) + spanH(o.row, s[1])) - Math.max(gy, rowY(o.row))
            if (w > 0 && h > 0) area += w * h
        }
        return area
    }

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.namespace: "qs-widgets"
    WlrLayershell.layer: Store.editing ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: noKeyboard ? WlrKeyboardFocus.None
        : Store.editing ? WlrKeyboardFocus.Exclusive
        : occupancy === 0 ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: live ? null : nothing
    Region { id: nothing }

    function fitGrid() {
        if (width <= 0 || height <= 0) return
        Store.cols = Math.floor((width - 2 * Store.margin + Store.gap) / (Store.minCell + Store.gap))
        Store.rows = Math.floor((height - 2 * Store.margin + Store.gap) / (Store.minCell + Store.gap))
    }
    onOccupancyChanged: if (Store.menu && screen && Store.menu.screen === screen.name) Store.menu = null
    onWidthChanged: fitGrid()
    onHeightChanged: fitGrid()

    // Hyprland's window data is a snapshot: refresh it when something that changes coverage happens
    Timer {
        id: refresh
        interval: 40
        onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); Hyprland.refreshMonitors() }
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (["openwindow", "closewindow", "movewindowv2", "changefloatingmode", "fullscreen", "workspacev2", "focusedmonv2", "activespecial"].indexOf(e.name) >= 0)
                refresh.restart()
        }
    }
    Component.onCompleted: refresh.start()

    FocusScope {
        id: scope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (Store.menu) Store.menu = null
            else Store.editing = false
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: Store.editing ? 0.28 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: m => {
                scope.forceActiveFocus()
                const open = Store.menu !== null
                Store.menu = null
                if (m.button === Qt.RightButton && !open) Store.menu = { screen: win.screen.name, uid: 0, x: m.x, y: m.y }
            }
        }

        // drop target while dragging
        Rectangle {
            visible: win.ghost !== null
            readonly property var span: win.ghost ? Store.spans[win.ghost.size] : [1, 1]
            x: win.ghost ? win.colX(win.ghost.col) : 0
            y: win.ghost ? win.rowY(win.ghost.row) : 0
            width: win.ghost ? win.spanW(win.ghost.col, span[0]) : 0
            height: win.ghost ? win.spanH(win.ghost.row, span[1]) : 0
            radius: Theme.radiusCard
            color: Theme.alpha(win.ghost && win.ghost.ok ? Theme.accent : Theme.destructive, 0.16)
            border.width: 1
            border.color: Theme.alpha(win.ghost && win.ghost.ok ? Theme.accent : Theme.destructive, 0.8)
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }

        Repeater {
            model: Store.items
            WidgetFrame { layer_: win }
        }

        Gallery {
            id: gallery
            screenName: win.screen ? win.screen.name : ""
            shown: Store.editing && win.ghost === null
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.galleryTop ? (shown ? 14 : -height - 8) : (shown ? parent.height - height - 14 : parent.height + 8)
            onShownChanged: if (shown) win.galleryTop = win.hiddenBy(true) < win.hiddenBy(false)
        }

        DeskMenu {
            visible: Store.menu !== null && !!win.screen && Store.menu.screen === win.screen.name
            x: Store.menu ? Math.max(8, Math.min(parent.width - width - 8, Store.menu.x)) : 0
            y: Store.menu ? Math.max(8, Math.min(parent.height - height - 8, Store.menu.y)) : 0
        }
    }

    Connections {
        target: Store
        function onEditingChanged() { if (Store.editing) scope.forceActiveFocus() }
    }
}
