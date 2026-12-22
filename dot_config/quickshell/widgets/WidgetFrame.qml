import QtQuick
import QtQuick.Effects
import "../common"

// One widget card: glass, content, dimming, right-click menu, and dragging in edit mode.
Item {
    id: frame
    required property int uid
    required property string type
    required property string size
    required property int col
    required property int row
    required property var layer_

    readonly property bool live: layer_.live
    readonly property var span: Store.spans[size]
    property bool dragging: false
    property point grab
    property point drag
    property bool ready: false

    // the stored cell, pulled back on screen if this grid is smaller than the one it was saved on
    readonly property int atCol: Math.max(0, Math.min(col, Store.cols - span[0]))
    readonly property int atRow: Math.max(0, Math.min(row, Store.rows - span[1]))
    width: layer_.spanW(atCol, span[0])
    height: layer_.spanH(atRow, span[1])
    x: dragging ? drag.x : layer_.colX(atCol)
    y: dragging ? drag.y : layer_.rowY(atRow)
    z: dragging ? 10 : 0
    scale: dragging && !Theme.reduceMotion ? 1.03 : 1
    Behavior on x { enabled: frame.ready && !frame.dragging && !Theme.reduceMotion; NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    Behavior on y { enabled: frame.ready && !frame.dragging && !Theme.reduceMotion; NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    function dragStart(px, py) {
        grab = Qt.point(px - x, py - y)
        drag = Qt.point(x, y)
        dragging = true
    }
    function dragTo(px, py) {
        drag = Qt.point(px - grab.x, py - grab.y)
        const c = Math.max(0, Math.min(Store.cols - span[0], Math.round((drag.x - Store.margin) / layer_.pitchX)))
        const r = Math.max(0, Math.min(Store.rows - span[1], Math.round((drag.y - Store.margin) / layer_.pitchY)))
        layer_.ghost = { col: c, row: r, size: size, ok: Store.fits(c, r, size, uid) }
    }
    function dragEnd() {
        const g = layer_.ghost
        dragging = false
        if (g && g.ok) Store.move(uid, g.col, g.row)
        layer_.ghost = null
    }

    Glass {
        anchors.fill: parent
        radius: Theme.radiusCard
        elevation: 1
        fill: Theme.glass
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 1 - 0.45 * frame.layer_.dim
        layer.enabled: frame.layer_.dim > 0
        layer.effect: MultiEffect { saturation: -frame.layer_.dim }
        Loader {
            id: loader
            anchors.fill: parent
        }
    }

    // right-click: size / remove menu (left clicks pass through to the widget)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onPressed: m => {
            const p = mapToItem(frame.parent, m.x, m.y)
            Store.menu = { screen: frame.layer_.screen.name, uid: frame.uid, x: p.x, y: p.y }
        }
    }

    // edit mode: the whole card is a drag handle
    MouseArea {
        anchors.fill: parent
        enabled: Store.editing
        visible: enabled
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true
        onPressed: m => {
            Store.menu = null
            const p = mapToItem(frame.parent, m.x, m.y)
            frame.dragStart(p.x, p.y)
        }
        onPositionChanged: m => {
            const p = mapToItem(frame.parent, m.x, m.y)
            frame.dragTo(p.x, p.y)
        }
        onReleased: frame.dragEnd()
        onCanceled: frame.dragEnd()
    }

    Pressable {
        visible: Store.editing && !frame.dragging
        x: -8; y: -8
        width: 24; height: 24
        pressScale: 0.88
        onClicked: Store.remove(frame.uid)
        Rectangle {
            anchors.fill: parent
            radius: 12
            color: parent.hovered ? "#f2f2f4" : "#d8d8dc"
            Rectangle { anchors.centerIn: parent; width: 10; height: 2; radius: 1; color: "#1c1c1e" }
        }
    }

    Component.onCompleted: {
        const c = Store.info(type)
        if (c) loader.setSource(c.file, { host: frame })
        Qt.callLater(() => frame.ready = true)
    }
}
