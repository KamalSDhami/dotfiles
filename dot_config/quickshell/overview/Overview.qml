import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"
import "Layout.js" as Layout

// Mission Control (SUPER+Tab, F3 key, 3-finger swipe up). Wallpaper backdrop, the desktops of this monitor along the top,
// every window of one desktop spread below without overlap as live captures: the current one, or the one
// hovered in the strip. Esc or a click on empty space closes. Drag a window onto a desktop to move it there.
// Layer: Top, so the (Overlay) menu bar stays visible above it.
PanelWindow {
    id: win

    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property var ws: monitor ? monitor.activeWorkspace : null
    readonly property bool onThisScreen: Mc.targetScreen !== ""
        ? (!!screen && screen.name === Mc.targetScreen)
        : (!Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name)
    readonly property bool active: Ui.open === "overview" && onThisScreen

    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: Motion.ms(win.active ? 420 : 300)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
    }

    visible: active || reveal > 0.001
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-overview"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // ---- geometry (scales with the monitor) ----
    readonly property real sw: screen ? screen.width : 1366
    readonly property real sh: screen ? screen.height : 768
    // shrinks when many desktops would not fit between the edges and "+"
    readonly property real thumbW: Math.round(Math.min(Math.max(120, Math.min(200, sw * 0.108)),
                                                       (sw - 190 - 18 * (desktops.length - 1)) / Math.max(1, desktops.length)))
    readonly property real thumbH: Math.round(thumbW * sh / sw)
    readonly property real stripY: Theme.barHeight + 12
    readonly property real stripH: thumbH + 28
    readonly property real dividerY: stripY + stripH + 8
    readonly property real padX: Math.round(sw * 0.045)
    readonly property real areaX: padX
    readonly property real areaY: dividerY + 20
    readonly property real areaW: sw - padX * 2
    readonly property real areaH: sh - areaY - 36
    readonly property real captionH: 30

    // desktop previewed by hovering it in the strip, 0 = the current one
    property int previewId: 0
    property int hoverId: 0
    // desktop of the window being dragged, 0 = no drag
    property int dragFrom: 0
    property var dragEntry: null
    property var menuEntry: null
    readonly property var shownWs: {
        if (previewId > 0)
            for (const d of desktops) if (d.id === previewId) return d.ws
        return ws
    }
    readonly property int shownId: previewId > 0 ? previewId : ws ? ws.id : 0

    Timer {
        id: previewT
        interval: 180
        onTriggered: {
            if (win.dragFrom > 0 || win.menuEntry) return
            win.sel = -1
            win.previewId = win.ws && win.hoverId === win.ws.id ? 0 : win.hoverId
        }
    }
    onWsChanged: previewId = 0

    function cancel() {
        previewId = 0
        Ui.close()
    }

    onActiveChanged: {
        previewT.stop()
        menuEntry = null
        dragFrom = 0
        if (active) {
            Hyprland.refreshToplevels()
            Hyprland.refreshWorkspaces()
            previewId = 0
            sel = -1
            keys.forceActiveFocus()
        }
    }

    // keep the snapshot of Hyprland's windows fresh while open (a window moved to another desktop, closed, retitled...);
    // the second refresh catches the new sizes once the layout has settled
    Timer { id: refreshT; interval: 50; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces() } }
    Timer { id: settleT; interval: 420; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces() } }
    Connections {
        target: Hyprland
        enabled: win.active
        function onRawEvent(e) {
            const n = e.name
            if (n === "openwindow" || n === "closewindow" || n === "movewindowv2" || n === "windowtitlev2" || n === "fullscreen" || n === "createworkspacev2" || n === "destroyworkspacev2") {
                refreshT.restart()
                settleT.restart()
            }
        }
    }

    // ---- data ----
    readonly property string wallpaper: Wallpapers.current ? "file://" + Wallpapers.current : ""

    readonly property var desktops: {
        const byId = {}
        for (const w of Hyprland.workspaces.values) byId[w.id] = w
        return Mc.desktopIds(monitor).map(id => ({ id: id, ws: byId[id] || null }))
    }

    readonly property var entries: {
        if (!shownWs || !monitor) return []
        const list = []
        for (const t of shownWs.toplevels.values) {
            const o = t.lastIpcObject
            if (!o || !o.at || !o.size || o.size[0] < 2 || o.size[1] < 2 || o.hidden) continue
            list.push({
                addr: o.address || t.address, t: t, cls: o.class || "", title: t.title || o.title || "", desk: shownWs.id,
                rx: o.at[0] - monitor.x, ry: o.at[1] - monitor.y, rw: o.size[0], rh: o.size[1]
            })
        }
        list.sort((a, b) => (a.ry - b.ry) || (a.rx - b.rx))
        const slots = Layout.pack(list.map(e => ({ x: e.rx, y: e.ry, w: e.rw, h: e.rh })), areaW, areaH, 30, captionH, 0.78)
        return list.map((e, i) => Object.assign(e, { sx: areaX + slots[i].x, sy: areaY + slots[i].y, sw: slots[i].w, sh: slots[i].h }))
    }

    property int sel: -1

    function moveSel(dx, dy) {
        const n = entries.length
        if (n === 0) return
        if (sel < 0 || sel >= n) { sel = 0; return }
        const c = entries[sel]
        const cx = c.sx + c.sw / 2, cy = c.sy + c.sh / 2
        let best = -1, bestD = 1e12
        for (let i = 0; i < n; i++) {
            if (i === sel) continue
            const e = entries[i]
            const ex = e.sx + e.sw / 2 - cx, ey = e.sy + e.sh / 2 - cy
            if (dx > 0 && ex <= 4) continue
            if (dx < 0 && ex >= -4) continue
            if (dy > 0 && ey <= 4) continue
            if (dy < 0 && ey >= -4) continue
            const d = dx !== 0 ? Math.abs(ex) + Math.abs(ey) * 3 : Math.abs(ey) + Math.abs(ex) * 3
            if (d < bestD) { bestD = d; best = i }
        }
        if (best >= 0) sel = best
    }

    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: { if (win.menuEntry) win.menuEntry = null; else win.cancel() }
        Keys.onPressed: e => {
            const n = win.entries.length
            if (e.key === Qt.Key_Right) win.moveSel(1, 0)
            else if (e.key === Qt.Key_Left) win.moveSel(-1, 0)
            else if (e.key === Qt.Key_Down) win.moveSel(0, 1)
            else if (e.key === Qt.Key_Up) win.moveSel(0, -1)
            else if (e.key === Qt.Key_Tab) win.sel = n ? (win.sel + 1) % n : -1
            else if (e.key === Qt.Key_Backtab) win.sel = n ? (win.sel - 1 + n) % n : -1
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                if (win.sel >= 0 && win.sel < n) Mc.focusWindow(win.entries[win.sel].addr)
            }
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) {
                const id = e.key - Qt.Key_0
                if (win.desktops.some(d => d.id === id)) Mc.goDesktop(id)
            }
            else return
            e.accepted = true
        }

        // backdrop: the wallpaper, darkened. It arrives fast so the real windows do not show through the fly-out.
        Item {
            anchors.fill: parent
            opacity: Math.min(1, win.reveal * 2.4)
            Rectangle { anchors.fill: parent; color: Theme.surface }
            Image {
                anchors.fill: parent
                source: win.wallpaper
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(win.sw, win.sh)
                asynchronous: true
                scale: 1.04 - 0.04 * win.reveal
            }
            Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.38) }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: win.cancel() }
        }

        // desktops
        Item {
            id: stripBox
            x: 0
            y: win.stripY - (1 - win.reveal) * (win.stripH + win.stripY + 10)
            width: parent.width
            height: win.stripH
            opacity: Math.min(1, win.reveal * 1.6)
            DesktopStrip {
                id: deskStrip
                anchors.fill: parent
                desktops: win.desktops
                currentId: win.ws ? win.ws.id : 0
                previewId: win.previewId
                dragFrom: win.dragFrom
                thumbW: win.thumbW
                thumbH: win.thumbH
                monitor: win.monitor
                wallpaper: win.wallpaper
                capturing: win.visible
                onChosen: id => { if (id === (win.ws ? win.ws.id : 0)) win.cancel(); else Mc.goDesktop(id) }
                onAdded: if (win.monitor) Mc.addDesktop(win.monitor.name)
                onRemoved: id => { previewT.stop(); win.previewId = 0; Mc.removeDesktop(id) }
                // 0 = the pointer left: crossing the strip on the way elsewhere previews nothing
                onHovered: id => { win.hoverId = id; if (id > 0) previewT.restart(); else previewT.stop() }
                onReordered: (from, to) => { previewT.stop(); win.previewId = 0; Mc.reorder(from, to) }
            }
        }
        Rectangle {
            x: 0
            y: win.dividerY
            width: parent.width
            height: 1
            opacity: win.reveal
            color: Theme.alpha(Theme.fg, 0.16)
        }

        // where the dragged window came from
        Rectangle {
            readonly property var from: win.dragEntry
            visible: win.dragFrom > 0 && from !== null
            x: from ? from.sx : 0
            y: from ? from.sy : 0
            width: from ? from.sw : 0
            height: from ? from.sh : 0
            radius: 10
            color: Theme.alpha(Theme.fg, 0.07)
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.22)
        }

        // windows
        Repeater {
            id: tiles
            model: ScriptModel { values: win.entries; objectProp: "addr" }
            delegate: WindowTile {
                required property var modelData
                required property int index
                entry: modelData
                p: win.reveal
                strip: deskStrip
                selected: win.sel === index
                capturing: win.visible
                onPicked: Mc.focusWindow(modelData.addr)
                onDragStarted: { previewT.stop(); win.dragEntry = modelData; win.dragFrom = modelData.desk }
                onDragFinished: win.dragFrom = 0
                onDropped: target => {
                    if (target === -1) Mc.moveToNew(modelData.addr, win.monitor ? win.monitor.name : "")
                    else Mc.moveWindow(modelData.addr, target)
                }
                onCloseRequested: Mc.closeWindow(modelData.addr)
                onMenuRequested: (x, y) => { previewT.stop(); menu.atX = x; menu.atY = y; win.menuEntry = modelData }
            }
        }

        // nothing on this desktop
        Label {
            visible: win.entries.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.areaY + win.areaH / 2 - 10
            opacity: win.reveal
            text: "No windows on Desktop " + win.shownId
            font.pixelSize: 15
            font.weight: Font.Medium
            color: Theme.alpha(Theme.fg, 0.7)
        }

        WindowMenu {
            id: menu
            anchors.fill: parent
            z: 200
            entry: win.menuEntry
            desktopIds: win.desktops.map(d => d.id)
            monitorName: win.monitor ? win.monitor.name : ""
            onDismissed: win.menuEntry = null
        }
    }
}
