import QtQuick
import "../common"

Pressable {
    id: root
    property string text
    property bool primary: false
    property bool danger: false
    property bool active: true
    implicitWidth: label.implicitWidth + 24
    implicitHeight: 26
    opacity: active ? 1 : 0.45
    enabled: active
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.primary ? Theme.accent : Theme.alpha(Theme.fg, root.pressed ? 0.26 : root.hovered ? 0.2 : 0.13)
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    Label {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.pixelSize: 12
        font.weight: Font.Medium
        color: root.primary ? Theme.accentFg : root.danger ? Theme.destructive : Theme.fg
    }
}
