import QtQuick
import "../common"

// Control Center toggle tile: round icon, title, subtitle.
Pressable {
    id: root
    property string iconName
    property string title
    property string subtitle
    property bool on: false
    property bool available: true
    implicitHeight: 62

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusCard
        color: root.hovered ? Theme.cardHover : Theme.card
        Behavior on color { ColorAnimation { duration: 150 } }
    }
    Rectangle {
        id: disc
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 16
        color: root.on ? Theme.primary : Theme.alpha(Theme.fg, 0.16)
        Behavior on color { ColorAnimation { duration: 180 } }
        Icon {
            anchors.centerIn: parent
            name: root.iconName
            size: 17
            color: root.on ? Theme.primaryFg : Theme.fg
        }
    }
    Column {
        anchors.left: disc.right
        anchors.leftMargin: 9
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Text {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.fgDim
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }
    opacity: available ? 1 : 0.45
    enabled: available
}
