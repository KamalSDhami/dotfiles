import QtQuick
import "../common"

// Small text button used inside list rows (Forget, Disconnect, Join...).
Pressable {
    id: root
    property alias text: label.text
    property bool prominent: false
    property bool danger: false
    implicitWidth: label.implicitWidth + 18
    implicitHeight: 22
    pressScale: 0.94
    Rectangle {
        anchors.fill: parent
        radius: 11
        color: root.prominent ? (root.pressed ? Theme.alpha(Theme.primary, 0.8) : Theme.primary)
             : root.pressed ? Theme.alpha(Theme.fg, 0.3) : root.hovered ? Theme.alpha(Theme.fg, 0.24) : Theme.alpha(Theme.fg, 0.16)
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    Label {
        id: label
        anchors.centerIn: parent
        font.pixelSize: 12
        font.weight: Font.Medium
        color: root.prominent ? Theme.primaryFg : root.danger ? Theme.error : Theme.fg
    }
}
