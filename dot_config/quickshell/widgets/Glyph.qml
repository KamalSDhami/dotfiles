import QtQuick
import Qt5Compat.GraphicalEffects
import "../common"

// Filled Phosphor glyph (MIT) from widgets/icons, for icons the shell set does not have.
Item {
    id: root
    property string name
    property real size: 18
    property color color: name === "sun" ? "#ffd60a" : Theme.fg
    implicitWidth: size
    implicitHeight: size

    Image {
        id: img
        anchors.fill: parent
        source: root.name ? Qt.resolvedUrl("icons/" + root.name + ".svg") : ""
        sourceSize: Qt.size(Math.ceil(root.size * 2), Math.ceil(root.size * 2))
        mipmap: true
        visible: false
    }
    ColorOverlay { anchors.fill: img; source: img; color: root.color }
}
