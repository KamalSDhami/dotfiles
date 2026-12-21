import QtQuick

// macOS-style toggle. Knob stretches while pressed, like the system switch.
Item {
    id: root
    property bool checked: false
    signal toggled()
    implicitWidth: 40
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.primary : Theme.alpha(Theme.fg, 0.2)
        Behavior on color { ColorAnimation { duration: 180 } }
    }
    Rectangle {
        id: knob
        y: 2
        height: parent.height - 4
        width: area.pressed ? height + 4 : height
        radius: height / 2
        x: root.checked ? parent.width - width - 2 : 2
        color: root.checked ? Theme.primaryFg : "#ffffff"
        Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on color { ColorAnimation { duration: 180 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
