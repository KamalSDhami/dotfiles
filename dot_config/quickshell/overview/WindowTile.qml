import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// One window in Mission Control: a live capture that flies from the window's real rect (p = 0)
// to its slot in the layout (p = 1). Drag it onto a desktop thumbnail to move it there.
Item {
    id: root
    required property var entry
    required property real p
    required property Item proxy
    required property bool capturing
    property bool selected: false
    signal picked()
    signal dragMoved(real x, real y)
    signal dropped(real x, real y)

    readonly property string capKey: entry.rw + "x" + entry.rh
    readonly property bool dragging: area.drag.active
    readonly property bool lit: area.containsMouse || selected

    readonly property real baseX: entry.rx + (entry.sx - entry.rx) * p
    readonly property real baseY: entry.ry + (entry.sy - entry.ry) * p
    width: entry.rw + (entry.sw - entry.rw) * p
    height: entry.rh + (entry.sh - entry.rh) * p
    x: dragging ? proxy.x : baseX
    y: dragging ? proxy.y : baseY
    z: dragging ? 100 : lit ? 10 : 0

    // tile scale: grows a touch on hover, shrinks while dragged (about the grab point)
    property real grabX: width / 2
    property real grabY: height / 2
    property real ds: dragging ? 0.55 : lit && p > 0.95 ? 1.03 : 1
    Behavior on ds { NumberAnimation { duration: Motion.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    transform: Scale { origin.x: root.grabX; origin.y: root.grabY; xScale: root.ds; yScale: root.ds }

    // dark ring + accent ring on hover/selection
    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: 11
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.45)
    }
    Rectangle {
        id: placeholder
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
        anchors.fill: parent
        radius: 10
        color: "transparent"
        border.width: root.lit ? 2 : 1
        border.color: root.lit ? Theme.alpha(Theme.fg, 0.9) : Theme.alpha(Theme.fg, 0.2)
        Behavior on border.color { ColorAnimation { duration: Motion.ms(140) } }
    }

    // app icon + title under the tile
    readonly property string iconSource: {
        const cls = entry.cls
        if (!cls) return ""
        const e = DesktopEntries.heuristicLookup(cls)
        return e && e.icon ? Quickshell.iconPath(e.icon, true) : Quickshell.iconPath(cls.toLowerCase(), true)
    }
    Row {
        id: caption
        y: parent.height + 7
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        opacity: Math.max(0, (root.p - 0.55) / 0.45) * (root.dragging ? 0 : 1)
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
        cursorShape: Qt.PointingHandCursor
        drag.target: root.proxy
        drag.threshold: 8
        onPressed: m => {
            root.proxy.x = root.baseX
            root.proxy.y = root.baseY
            root.grabX = m.x
            root.grabY = m.y
        }
        onPositionChanged: m => {
            if (drag.active) {
                const pt = mapToItem(root.parent, m.x, m.y)
                root.dragMoved(pt.x, pt.y)
            }
        }
        onReleased: m => {
            if (drag.active) {
                const pt = mapToItem(root.parent, m.x, m.y)
                root.dropped(pt.x, pt.y)
            }
        }
        onClicked: root.picked()
    }
}
