import QtQuick
import "../common"

// Round Control Center button: one glyph. Solid white with an accent glyph when on.
Pressable {
    id: root
    property string glyph
    property bool on: false
    property bool filled: false
    pressScale: 0.92
    implicitWidth: Theme.tileHeight
    implicitHeight: Theme.tileHeight

    Card { anchors.fill: parent; radius: height / 2; hovered: root.hovered }
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "#ffffff"
        opacity: root.on ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }
    Icon {
        anchors.centerIn: parent
        name: root.glyph
        size: 22
        filled: root.on || root.filled
        color: root.on ? Theme.accent : Theme.fg
    }
}
