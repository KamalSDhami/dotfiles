import QtQuick
import "../common"

// Hover/press capsule used for every clickable bar item. The hit area is the full bar height (so the top screen edge
// is a target); the visible capsule is inset 3 px.
Pressable {
    id: root
    property bool active: false
    property real padding: 8
    default property alias content: slot.data
    implicitWidth: slot.childrenRect.width + padding * 2
    implicitHeight: Theme.barHeight
    pressScale: 1

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 4
        radius: 6
        color: root.pressed ? Theme.pressFill : (root.active || root.hovered) ? Theme.hoverFill : "transparent"
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    Item {
        id: slot
        x: root.padding
        width: childrenRect.width
        height: parent.height - 0.5
    }
}
