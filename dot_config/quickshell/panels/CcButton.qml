import QtQuick
import "../common"

// Small square Control Center button: one glyph.
Pressable {
    id: root
    property string glyph
    property bool on: false
    property bool filled: false
    pressScale: 0.94
    implicitHeight: 62

    Card { anchors.fill: parent; radius: 26; hovered: root.hovered }
    Rectangle {
        anchors.centerIn: parent
        width: 40; height: 40; radius: 20
        color: root.on ? Theme.primary : Theme.alpha(Theme.fg, 0.14)
        Behavior on color { ColorAnimation { duration: 180 } }
    }
    Icon {
        anchors.centerIn: parent
        name: root.glyph
        size: 19
        filled: root.on || root.filled
        color: root.on ? Theme.primaryFg : Theme.fg
    }
}
