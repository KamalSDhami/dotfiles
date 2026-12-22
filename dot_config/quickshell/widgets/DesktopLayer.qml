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
    readonly property int originX: Math.max(Store.margin, Math.round((width - (Store.cols * Store.pitch - Store.gap)) / 2))
    readonly property int originY: Store.margin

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
        Store.cols = Math.floor((width - 2 * Store.margin + Store.gap) / Store.pitch)
        Store.rows = Math.floor((height - Store.margin + Store.gap) / Store.pitch)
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
            x: win.ghost ? win.originX + win.ghost.col * Store.pitch : 0
            y: win.ghost ? win.originY + win.ghost.row * Store.pitch : 0
            width: span[0] * Store.pitch - Store.gap
            height: span[1] * Store.pitch - Store.gap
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
            y: shown ? parent.height - height - 14 : parent.height + 8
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
