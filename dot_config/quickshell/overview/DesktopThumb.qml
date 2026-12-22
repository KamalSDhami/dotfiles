import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// One desktop in the strip: wallpaper plus its windows, "Desktop N" under it.
// The blue-ish ring marks the current desktop; an x shows on hover for an empty one.
Item {
    id: root
    required property var desk
    required property real thumbW
    required property real thumbH
    required property var monitor
    required property string wallpaper
    required property bool current
    required property bool removable
    required property bool dropTarget
    required property bool capturing
    signal chosen()
    signal removeRequested()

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
    readonly property bool empty: wins.length === 0
    readonly property bool hovered: area.containsMouse || xArea.containsMouse

    width: thumbW
    height: thumbH + 28
    property real zoom: dropTarget ? 1.08 : hovered ? 1.03 : 1
    Behavior on zoom { NumberAnimation { duration: Motion.ms(180); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    Item {
        id: face
        width: root.thumbW
        height: root.thumbH
        scale: root.zoom
        transformOrigin: Item.Center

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
                    readonly property real k: root.thumbW / Math.max(1, root.monitor.width)
                    x: (modelData.o.at[0] - root.monitor.x) * k
                    y: (modelData.o.at[1] - root.monitor.y) * k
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
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: root.current || root.dropTarget ? -3 : 0
            radius: root.current || root.dropTarget ? 12 : 9
            color: "transparent"
            border.width: root.current || root.dropTarget ? 2.5 : 1
            border.color: root.dropTarget ? Theme.fg : root.current ? Theme.primary : Theme.alpha(Theme.fg, root.hovered ? 0.45 : 0.22)
            Behavior on border.color { ColorAnimation { duration: Motion.ms(140) } }
        }
    }

    Label {
        y: root.thumbH + 8
        width: root.thumbW
        horizontalAlignment: Text.AlignHCenter
        text: "Desktop " + root.deskId
        font.pixelSize: 12
        font.weight: root.current ? Font.DemiBold : Font.Medium
        color: Theme.alpha(Theme.fg, root.current || root.hovered ? 1 : 0.8)
    }

    MouseArea {
        id: area
        x: 0
        y: 0
        width: root.thumbW
        height: root.thumbH + 28
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.chosen()
    }

    // remove: only for an empty desktop, only on hover
    Rectangle {
        id: xBtn
        x: -9
        y: -9
        width: 22
        height: 22
        radius: 11
        visible: opacity > 0.01
        opacity: root.removable && root.empty && root.hovered ? 1 : 0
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
