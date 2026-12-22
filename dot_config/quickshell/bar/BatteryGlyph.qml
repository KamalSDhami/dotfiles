import QtQuick
import "../common"

// macOS menu bar battery glyph drawn with Rectangles and a charging lightning bolt.
Item {
    id: root
    property real percent: 0
    property bool charging: false
    property color color: Theme.fg
    implicitWidth: 25
    implicitHeight: 12

    Rectangle {
        id: body
        width: 22
        height: 11.5
        radius: 3.5
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.fg, 0.45)
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            x: 2
            y: 2
            height: parent.height - 4
            radius: 2
            width: Math.max(2, (body.width - 4) * Math.max(0, Math.min(100, root.percent)) / 100)
            color: root.color
        }
    }

    Rectangle {
        width: 1.5
        height: 4
        radius: 1
        x: body.width + 1
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.alpha(Theme.fg, 0.45)
    }

    Icon {
        visible: root.charging
        anchors.centerIn: body
        name: "lightning"
        filled: true
        size: 16
        color: "#cc1c1c1e"
    }

    Icon {
        visible: root.charging
        anchors.centerIn: body
        name: "lightning"
        filled: true
        size: 13
        color: Theme.fg
    }
}
