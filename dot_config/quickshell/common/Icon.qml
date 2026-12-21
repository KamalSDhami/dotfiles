import QtQuick
import Qt5Compat.GraphicalEffects

// Adwaita symbolic icon, recoloured to `color`. name: "status/battery-level-80-symbolic"
Item {
    id: root
    property string name
    property color color: Theme.fg
    property real size: 16
    implicitWidth: size
    implicitHeight: size

    Image {
        id: img
        anchors.fill: parent
        source: root.name ? Theme.iconDir + root.name + ".svg" : ""
        sourceSize: Qt.size(root.size * 2, root.size * 2)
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
