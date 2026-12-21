import QtQuick
import "../common"

// Hover/press capsule used for every clickable bar item.
Pressable {
    id: root
    property bool active: false
    property real padding: 8
    default property alias content: slot.data
    implicitWidth: slot.childrenRect.width + padding * 2
    implicitHeight: 22
    pressScale: 0.96

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: root.pressed ? Theme.pressFill : (root.active || root.hovered) ? Theme.hoverFill : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    Item {
        id: slot
        x: root.padding
        width: childrenRect.width
        height: parent.height
    }
}
