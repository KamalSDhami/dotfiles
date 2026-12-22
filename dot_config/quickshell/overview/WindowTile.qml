import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// One window in Mission Control: a live capture that flies from the window's real rect (p = 0)
// to its slot in the layout (p = 1). Hover lifts it; drag it onto a desktop to move it there.
Item {
    id: root
    required property var entry
    required property real p
    required property bool capturing
    required property var strip
    property bool selected: false
    signal picked()
    signal menuRequested(real x, real y)
    signal closeRequested()
    signal dragStarted()
    signal dragFinished()
    signal dropped(int target)

    readonly property string capKey: entry.rw + "x" + entry.rh
    readonly property bool lit: area.containsMouse || selected

    // ---- drag: the grab point stays under the pointer, the tile scales about it ----
    property bool dragging: false
    property bool settling: false
    readonly property bool lifted: dragging || settling
    property real ox: 0
    property real oy: 0
    property real grabX: width / 2
    property real grabY: height / 2
    // small enough to see the drop target under it
    readonly property real dragScale: {
        const k = Mc.dragOver !== 0 ? 0.72 : 1.7
        return Math.min(1, strip.thumbW * k / Math.max(1, width), strip.thumbH * k / Math.max(1, height))
    }

    function startDrag(grabbedX, grabbedY) {
        settle.stop()
        grabX = grabbedX
        grabY = grabbedY
        dragging = true
        dragStarted()
    }
    function dragTo(px, py) {
        ox = px - grabX - baseX
        oy = py - grabY - baseY
        Mc.dragOver = strip.idAt(parent, px, py)
    }
    function endDrag() {
        const target = Mc.dragOver
        const c = target !== 0 && target !== entry.desk ? strip.centreOf(parent, target) : null
        dragging = false
        settling = true
        settle.target = c ? target : 0
        if (c) {
            const s = Math.min(strip.thumbW * 0.7 / width, strip.thumbH * 0.7 / height)
            settle.toX = c.x - grabX - (width / 2 - grabX) * s - baseX
            settle.toY = c.y - grabY - (height / 2 - grabY) * s - baseY
            settle.toScale = s
        } else {
            settle.toX = 0
            settle.toY = 0
            settle.toScale = 1
        }
        Mc.dragOver = 0
        settle.start()
    }

    SequentialAnimation {
        id: settle
        property int target: 0
        property real toX: 0
        property real toY: 0
        property real toScale: 1
        ParallelAnimation {
            NumberAnimation { target: root; property: "ox"; to: settle.toX; duration: Motion.ms(280); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { target: root; property: "oy"; to: settle.toY; duration: Motion.ms(280); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { target: root; property: "ds"; to: settle.toScale; duration: Motion.ms(280); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { target: root; property: "opacity"; to: settle.target !== 0 ? 0 : 1; duration: Motion.ms(280); easing.type: Easing.InCubic }
        }
        ScriptAction {
            script: {
                if (settle.target !== 0) { root.dropped(settle.target); undo.restart() }
                else root.settling = false
                root.ds = Qt.binding(() => root.restScale)
                root.dragFinished()
            }
        }
    }
    // the window normally leaves this list once moved; if it did not, put the tile back
    Timer { id: undo; interval: 700; onTriggered: { root.settling = false; root.ox = 0; root.oy = 0; root.opacity = 1 } }

    readonly property real restScale: dragging ? dragScale : lit && p > 0.95 ? (area.pressed ? 1.0 : 1.04) : 1
    property real ds: restScale
    Behavior on ds { enabled: !root.settling; NumberAnimation { duration: Motion.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    transform: Scale { origin.x: root.grabX; origin.y: root.grabY; xScale: root.ds; yScale: root.ds }

    readonly property real baseX: entry.rx + (entry.sx - entry.rx) * p
    readonly property real baseY: entry.ry + (entry.sy - entry.ry) * p
    width: entry.rw + (entry.sw - entry.rw) * p
    height: entry.rh + (entry.sh - entry.rh) * p
    x: baseX + ox
    y: baseY + oy
    z: lifted ? 100 : lit ? 10 : 0

    // tiles that arrive while Mission Control is already open (desktop preview) fade in
    property real appear: 1
    NumberAnimation on appear { id: arrive; running: false; from: 0; to: 1; duration: Motion.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    Component.onCompleted: if (p > 0.98) arrive.start()
    Component.onDestruction: if (lifted) { Mc.dragOver = 0; dragFinished() }

    Item {
        anchors.fill: parent
        opacity: root.appear
        scale: 0.96 + 0.04 * root.appear

        RectangularShadow {
            anchors.fill: parent
            radius: 12
            offset: Qt.vector2d(0, root.lifted ? 24 : 12)
            blur: root.lifted ? 60 : 34
            color: Qt.rgba(0, 0, 0, 0.55)
            opacity: root.lifted ? 1 : root.lit ? 0.8 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.ms(180) } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: 11
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.45)
        }
        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Theme.alpha(Theme.surfaceContainerHigh, 0.9)
            Image {
                anchors.centerIn: parent
                width: 40
                height: 40
                source: root.iconSource
                sourceSize: Qt.size(80, 80)
                visible: !cap.hasContent
                asynchronous: true
            }
        }
        Rounded {
            anchors.fill: parent
            radius: 10
            Capture {
                id: cap
                anchors.fill: parent
                source: root.entry.t ? root.entry.t.wayland : null
                enabled: root.capturing
                live: true
                key: root.capKey
            }
        }
        Rectangle {
            readonly property bool ringed: root.lit || root.lifted
            anchors.fill: parent
            anchors.margins: ringed ? -3 : 0
            radius: ringed ? 13 : 10
            color: "transparent"
            border.width: ringed ? 3 : 1
            border.color: ringed ? Theme.accent : Theme.alpha(Theme.fg, 0.2)
            Behavior on border.color { ColorAnimation { duration: Motion.ms(140) } }
        }

        // says the tile can be dragged, shortly after the pointer rests on it
        Rectangle {
            id: hint
            property bool due: false
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - height - 10
            width: hintRow.implicitWidth + 22
            height: 26
            radius: 13
            color: Qt.rgba(0.11, 0.11, 0.12, 0.82)
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.18)
            visible: opacity > 0.01
            opacity: due && area.containsMouse && !root.lifted && root.width > 150 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.ms(160) } }
            Timer { running: area.containsMouse; interval: 300; onTriggered: hint.due = true; onRunningChanged: if (!running) hint.due = false }
            Row {
                id: hintRow
                anchors.centerIn: parent
                spacing: 6
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "dots-three"; bold: true; size: 14 }
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Drag to a desktop"; font.pixelSize: 11; font.weight: Font.DemiBold }
            }
        }
    }

    // app icon + title under the tile
    readonly property string iconSource: {
        const cls = entry.cls
        if (!cls) return ""
        const e = DesktopEntries.heuristicLookup(cls)
        return e && e.icon ? Quickshell.iconPath(e.icon, true) : Quickshell.iconPath(cls.toLowerCase(), true)
    }
    Row {
        y: parent.height + 9
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        opacity: Math.max(0, (root.p - 0.55) / 0.45) * (root.lifted ? 0 : root.appear)
        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            source: root.iconSource
            sourceSize: Qt.size(32, 32)
            visible: source != ""
            asynchronous: true
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Math.max(60, root.width - 30))
            text: root.entry.title || root.entry.cls
            elide: Text.ElideRight
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Theme.alpha(Theme.fg, root.lit ? 1 : 0.8)
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: root.dragging || (pressed && pressedButtons & Qt.LeftButton) ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property point start
        property point grab
        property bool moved: false
        onPressed: m => {
            start = mapToItem(root.parent, m.x, m.y)
            grab = Qt.point(m.x, m.y)
            moved = false
        }
        onPositionChanged: m => {
            if (!(pressedButtons & Qt.LeftButton) || root.settling) return
            const at = mapToItem(root.parent, m.x, m.y)
            if (!root.dragging) {
                if (Math.hypot(at.x - start.x, at.y - start.y) < 8) return
                moved = true
                root.startDrag(grab.x, grab.y)
            }
            root.dragTo(at.x, at.y)
        }
        onReleased: m => {
            if (root.dragging) root.endDrag()
            else if (moved || !containsMouse) return
            else if (m.button === Qt.LeftButton) root.picked()
            else if (m.button === Qt.MiddleButton) root.closeRequested()
            else {
                const at = mapToItem(root.parent, m.x, m.y)
                root.menuRequested(at.x, at.y)
            }
        }
        onCanceled: if (root.dragging) { Mc.dragOver = 0; root.endDrag() }
    }
}
