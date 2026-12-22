import QtQuick
import "../common"
import "../services"

// Desktop thumbnails along the top, "+" at the right edge.
Item {
    id: root
    required property var desktops
    required property int currentId
    required property real thumbW
    required property real thumbH
    required property var monitor
    required property string wallpaper
    required property bool capturing
    signal chosen(int id)
    signal removed(int id)
    signal added()

    implicitHeight: thumbH + 28

    function idAt(source, x, y) {
        for (let i = 0; i < rep.count; i++) {
            const it = rep.itemAt(i)
            if (!it) continue
            const p = it.mapFromItem(source, x, y)
            if (p.x >= -6 && p.x <= it.thumbW + 6 && p.y >= -6 && p.y <= it.thumbH + 6) return it.deskId
        }
        return 0
    }

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 18
        Repeater {
            id: rep
            model: root.desktops
            delegate: DesktopThumb {
                required property var modelData
                desk: modelData
                thumbW: root.thumbW
                thumbH: root.thumbH
                monitor: root.monitor
                wallpaper: root.wallpaper
                capturing: root.capturing
                current: modelData.id === root.currentId
                removable: root.desktops.length > 1
                dropTarget: Mc.dragOver === modelData.id
                onChosen: root.chosen(modelData.id)
                onRemoveRequested: root.removed(modelData.id)
            }
        }
    }

    Item {
        id: plus
        width: 40
        height: 40
        anchors.right: parent.right
        anchors.rightMargin: 36
        y: root.thumbH / 2 - 20
        scale: area.pressed ? 0.92 : area.containsMouse ? 1.06 : 1
        Behavior on scale { NumberAnimation { duration: Motion.ms(160); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Rectangle {
            anchors.fill: parent
            radius: 20
            color: Theme.alpha(Theme.fg, area.containsMouse ? 0.26 : 0.16)
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.28)
            Behavior on color { ColorAnimation { duration: Motion.ms(120) } }
        }
        Rectangle { anchors.centerIn: parent; width: 16; height: 2.5; radius: 1.25; color: Theme.fg }
        Rectangle { anchors.centerIn: parent; width: 2.5; height: 16; radius: 1.25; color: Theme.fg }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.added()
        }
    }
}
