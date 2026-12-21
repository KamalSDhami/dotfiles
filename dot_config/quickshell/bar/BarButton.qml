import QtQuick
import "../common"

// Hover/press capsule used for every clickable bar item. 20 px tall inside the 26 px bar.
Pressable {
    id: root
    property bool active: false
    property real padding: 8
    default property alias content: slot.data
    implicitWidth: slot.childrenRect.width + padding * 2
    implicitHeight: 20
    pressScale: 1

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: root.pressed ? Theme.pressFill : (root.active || root.hovered) ? Theme.hoverFill : "transparent"
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    Item {
        id: slot
        x: root.padding
        width: childrenRect.width
        height: parent.height
    }
}
