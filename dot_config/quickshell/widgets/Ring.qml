import QtQuick
import QtQuick.Shapes
import "../common"

// Progress ring. value is 0..1.
Item {
    id: root
    property real value: 0
    property real stroke: 6
    property color color: Theme.accent
    default property alias content: inner.data

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.alpha(Theme.fg, 0.14)
            strokeWidth: root.stroke
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (root.width - root.stroke) / 2; radiusY: (root.height - root.stroke) / 2
                startAngle: 0; sweepAngle: 360
            }
        }
        ShapePath {
            strokeColor: root.value > 0 ? root.color : "transparent"
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (root.width - root.stroke) / 2; radiusY: (root.height - root.stroke) / 2
                startAngle: -90; sweepAngle: 360 * Math.min(1, root.value)
            }
        }
    }
    Item { id: inner; anchors.fill: parent }
}
