import QtQuick

// Interactive area: instant press feedback (scale), hover state, left/right click, wheel.
Item {
    id: root
    property real pressScale: 0.97
    property alias hovered: area.containsMouse
    property alias pressed: area.pressed
    property alias cursorShape: area.cursorShape
    signal clicked()
    signal rightClicked()
    signal wheeled(var wheel)

    scale: pressed && enabled ? pressScale : 1
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: m => m.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: w => root.wheeled(w)
    }
}
