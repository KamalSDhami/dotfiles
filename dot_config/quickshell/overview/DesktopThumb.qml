import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// One desktop in the strip: wallpaper plus its windows, "Desktop N" under it.
// Accent ring = the current desktop, white ring = the one previewed below, accent glow = drop target.
Item {
    id: root
    required property var desk
    required property real thumbW
    required property real thumbH
    required property var monitor
    required property string wallpaper
    required property bool current
    required property bool previewed
    required property bool removable
    required property bool dropTarget
    required property bool dimmed
    required property bool lifted
    required property bool capturing
    signal chosen()
    signal removeRequested()
    signal pointed(bool over)
    signal dragging(real dx)
    signal dragEnded()

    readonly property int deskId: desk.id
    readonly property var wins: {
        const out = []
        if (!desk.ws) return out
        for (const t of desk.ws.toplevels.values) {
            const o = t.lastIpcObject
            if (o && o.at && o.size && !o.hidden) out.push({ t: t, o: o })
        }
        return out
    }
    readonly property bool hovered: area.containsMouse || xArea.containsMouse
    onHoveredChanged: pointed(hovered)

    width: thumbW
    height: thumbH + 28
    opacity: dimmed ? 0.62 : 1
    Behavior on opacity { NumberAnimation { duration: Motion.ms(160) } }

    property real zoom: dropTarget ? 1.14 : lifted ? 1.08 : hovered ? 1.04 : 1
    Behavior on zoom { NumberAnimation { duration: Motion.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    Item {
        id: face
        width: root.thumbW
        height: root.thumbH
        scale: root.zoom
        transformOrigin: Item.Center

        RectangularShadow {
            anchors.fill: parent
            radius: 10
            offset: Qt.vector2d(0, 6)
            blur: 22
            color: root.dropTarget ? Theme.alpha(Theme.accent, 0.55) : Qt.rgba(0, 0, 0, 0.45)
            opacity: root.dropTarget || root.lifted || root.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.ms(160) } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: 10
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.4)
        }
        Rounded {
            anchors.fill: parent
            radius: 9
            Rectangle { anchors.fill: parent; color: Theme.surfaceContainerLow }
            Image {
                anchors.fill: parent
                source: root.wallpaper
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(root.thumbW * 2, root.thumbH * 2)
                asynchronous: true
            }
            Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.12) }
            Repeater {
                model: root.wins
                delegate: Item {
                    required property var modelData
                    // the monitor goes to null while it is being removed
                    readonly property real k: root.monitor ? root.thumbW / Math.max(1, root.monitor.width) : 0
                    x: root.monitor ? (modelData.o.at[0] - root.monitor.x) * k : 0
                    y: root.monitor ? (modelData.o.at[1] - root.monitor.y) * k : 0
                    width: modelData.o.size[0] * k
                    height: modelData.o.size[1] * k
                    Rectangle { anchors.fill: parent; color: Theme.alpha(Theme.surfaceContainerHigh, 0.9); radius: 2 }
                    Capture {
                        anchors.fill: parent
                        source: modelData.t.wayland
                        enabled: root.capturing
                        live: false
                        key: modelData.o.size[0] + "x" + modelData.o.size[1]
                    }
                }
            }
            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.accent, 0.3)
                opacity: root.dropTarget ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Motion.ms(140) } }
            }
        }
        Rectangle {
            readonly property bool ringed: root.current || root.dropTarget || root.previewed
            anchors.fill: parent
            anchors.margins: ringed ? -3 : 0
            radius: ringed ? 12 : 9
            color: "transparent"
            border.width: ringed ? 2.5 : 1
            border.color: root.dropTarget || root.current ? Theme.accent
                : root.previewed ? Theme.fg : Theme.alpha(Theme.fg, root.hovered ? 0.45 : 0.22)
            Behavior on border.color { ColorAnimation { duration: Motion.ms(140) } }
        }
    }

    Label {
        y: root.thumbH + 10
        width: root.thumbW
        horizontalAlignment: Text.AlignHCenter
        text: root.dropTarget ? "Move here" : "Desktop " + root.deskId
        font.pixelSize: 12
        font.weight: root.current || root.dropTarget || root.previewed ? Font.DemiBold : Font.Medium
        color: Theme.alpha(Theme.fg, root.current || root.hovered || root.dropTarget || root.previewed ? 1 : 0.8)
    }

    MouseArea {
        id: area
        width: root.thumbW
        height: root.thumbH + 28
        hoverEnabled: true
        cursorShape: root.lifted ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        property real pressX: 0
        property bool moved: false
        // positions in the strip, so that the thumbnail moving under the pointer does not feed back
        onPressed: m => { pressX = mapToItem(root.parent, m.x, m.y).x; moved = false }
        onPositionChanged: m => {
            if (!pressed) return
            const dx = mapToItem(root.parent, m.x, m.y).x - pressX
            if (!moved && Math.abs(dx) < 10) return
            moved = true
            root.dragging(dx)
        }
        onReleased: { if (moved) root.dragEnded(); else if (containsMouse) root.chosen() }
    }

    // remove: on hover; its windows move to the desktop on the left
    Rectangle {
        x: -9
        y: -9
        width: 22
        height: 22
        radius: 11
        visible: opacity > 0.01
        opacity: root.removable && root.hovered && !root.lifted ? 1 : 0
        scale: opacity > 0.5 ? (xArea.pressed ? 0.92 : 1) : 0.7
        color: Theme.alpha(Theme.surfaceContainerHighest, 0.92)
        border.width: 1
        border.color: Theme.alpha(Theme.fg, 0.25)
        Behavior on opacity { NumberAnimation { duration: Motion.ms(120); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on scale { NumberAnimation { duration: Motion.ms(140); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Icon { anchors.centerIn: parent; name: "x"; bold: true; size: 11 }
        MouseArea {
            id: xArea
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeRequested()
        }
    }
}
