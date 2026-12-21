import QtQuick
import Qt5Compat.GraphicalEffects

// Phosphor icon (MIT, bundled in ../icons), recoloured to `color`.
// `filled` switches to the solid weight (SF Symbols ".fill"), `bold` to the heavier stroke used for small bar glyphs.
Item {
    id: root
    property string name
    property bool filled: false
    property bool bold: false
    property color color: Theme.fg
    property real size: 16
    implicitWidth: size
    implicitHeight: size

    Image {
        id: img
        anchors.fill: parent
        source: root.name ? Qt.resolvedUrl("../icons/" + (root.filled ? "fill" : root.bold ? "bold" : "regular") + "/" + root.name + ".svg") : ""
        sourceSize: Qt.size(Math.ceil(root.size * 2), Math.ceil(root.size * 2))
        smooth: true
        mipmap: true
        visible: false
    }
    ColorOverlay {
        anchors.fill: img
        source: img
        color: root.color
        Behavior on color { ColorAnimation { duration: 150 } }
    }
}
