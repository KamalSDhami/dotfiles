import QtQuick
import "../common"
import "../services"

// Desktop thumbnails along the top, "+" at the right edge. Hovering one previews it, dragging one reorders.
Item {
    id: root
    required property var desktops
    required property int currentId
    required property int previewId
    required property real thumbW
    required property real thumbH
    required property var monitor
    required property string wallpaper
    required property bool capturing
    // desktop of the window being dragged, 0 = nothing is dragged
    required property int dragFrom
    signal chosen(int id)
    signal removed(int id)
    signal added()
    signal hovered(int id)
    signal reordered(int from, int to)

    implicitHeight: thumbH + 28

    readonly property real spacing: 18
    readonly property real step: thumbW + spacing
    readonly property real startX: Math.round((width - (desktops.length * step - spacing)) / 2)

    // a desktop being dragged along the strip
    property int moving: -1
    property real movingDx: 0
    readonly property int movingTo: moving < 0 ? -1
        : Math.max(0, Math.min(desktops.length - 1, moving + Math.round(movingDx / step)))

    function slotOf(i) {
        if (moving < 0 || i === moving) return i
        if (moving < movingTo && i > moving && i <= movingTo) return i - 1
        if (moving > movingTo && i >= movingTo && i < moving) return i + 1
        return i
    }

    // what is under a dragged window: a desktop number, -1 for "+", 0 for nothing
    function idAt(source, x, y) {
        const q = plus.mapFromItem(source, x, y)
        if (desktops.length < 10 && q.x >= -16 && q.x <= plus.width + 16 && q.y >= -24 && q.y <= plus.height + 30) return -1
        for (let i = 0; i < rep.count; i++) {
            const it = rep.itemAt(i)
            if (!it) continue
            const p = it.mapFromItem(source, x, y)
            if (p.x >= -9 && p.x <= it.thumbW + 9 && p.y >= -12 && p.y <= it.thumbH + 34) return it.deskId
        }
        return 0
    }

    // centre of a drop target, in `source` coordinates
    function centreOf(source, id) {
        if (id === -1) return plus.mapToItem(source, plus.width / 2, plus.height / 2)
        for (let i = 0; i < rep.count; i++) {
            const it = rep.itemAt(i)
            if (it && it.deskId === id) return it.mapToItem(source, it.thumbW / 2, it.thumbH / 2)
        }
        return null
    }

    Repeater {
        id: rep
        model: root.desktops
        delegate: DesktopThumb {
            required property var modelData
            required property int index
            readonly property bool moved: root.moving === index
            x: root.startX + (moved ? index * root.step + root.movingDx : root.slotOf(index) * root.step)
            z: moved ? 5 : 0
            Behavior on x { enabled: root.moving >= 0 && !moved; NumberAnimation { duration: Motion.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            desk: modelData
            thumbW: root.thumbW
            thumbH: root.thumbH
            monitor: root.monitor
            wallpaper: root.wallpaper
            capturing: root.capturing
            current: modelData.id === root.currentId
            previewed: modelData.id === root.previewId
            removable: root.desktops.length > 1
            lifted: moved
            dropTarget: root.dragFrom > 0 && Mc.dragOver === modelData.id && modelData.id !== root.dragFrom
            dimmed: root.dragFrom > 0 && Mc.dragOver !== 0 && Mc.dragOver !== modelData.id
            onChosen: root.chosen(modelData.id)
            onRemoveRequested: root.removed(modelData.id)
            onPointed: over => root.hovered(over ? modelData.id : 0)
            onDragging: dx => { root.hovered(0); root.moving = index; root.movingDx = dx }
            onDragEnded: {
                const to = root.movingTo
                const from = modelData.id
                const toId = to >= 0 ? root.desktops[to].id : from
                root.moving = -1
                root.movingDx = 0
                if (toId !== from) root.reordered(from, toId)
            }
        }
    }

    Item {
        id: plus
        readonly property bool target: root.dragFrom > 0 && Mc.dragOver === -1
        visible: root.desktops.length < 10
        width: 40
        height: 40
        anchors.right: parent.right
        anchors.rightMargin: 36
        y: root.thumbH / 2 - 20
        scale: target ? 1.28 : area.pressed ? 0.92 : area.containsMouse ? 1.06 : 1
        Behavior on scale { NumberAnimation { duration: Motion.ms(180); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Rectangle {
            anchors.fill: parent
            radius: 20
            color: plus.target ? Theme.accent : Theme.alpha(Theme.fg, area.containsMouse ? 0.26 : 0.16)
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.28)
            Behavior on color { ColorAnimation { duration: Motion.ms(120) } }
        }
        Rectangle { anchors.centerIn: parent; width: 16; height: 2.5; radius: 1.25; color: Theme.fg }
        Rectangle { anchors.centerIn: parent; width: 2.5; height: 16; radius: 1.25; color: Theme.fg }
        Label {
            visible: plus.target
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height + 6
            text: "New desktop"
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.added()
        }
    }
}
