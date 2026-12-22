import QtQuick
import "../common"

// Capsule segmented control with a sliding thumb. options: [{ id, label }]
Item {
    id: root
    property var options: []
    property var current
    property real segment: 84
    signal picked(var id)
    implicitWidth: segment * options.length + 4
    implicitHeight: 28
    readonly property int index: Math.max(0, options.findIndex(o => o.id === current))

    Rectangle { anchors.fill: parent; radius: height / 2; color: Theme.alpha(Theme.fg, 0.1) }
    Rectangle {
        x: 2 + root.index * root.segment
        y: 2
        width: root.segment
        height: parent.height - 4
        radius: height / 2
        color: Theme.alpha(Theme.fg, 0.24)
        Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    }
    Row {
        x: 2
        Repeater {
            model: root.options
            delegate: Item {
                required property var modelData
                width: root.segment
                height: root.height
                Label { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 12; font.weight: modelData.id === root.current ? Font.DemiBold : Font.Normal }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.picked(modelData.id) }
            }
        }
    }
}
