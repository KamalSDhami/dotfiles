import QtQuick
import QtQuick.Effects

// Clips its children to a rounded rectangle (live window captures are plain rectangles).
Item {
    id: root
    property real radius: 10
    default property alias content: inner.data

    layer.enabled: true
    layer.smooth: true
    layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Item { id: inner; anchors.fill: parent }
    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.smooth: true
        Rectangle { anchors.fill: parent; radius: root.radius; color: "black" }
    }
}
