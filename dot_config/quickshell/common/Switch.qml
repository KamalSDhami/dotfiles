import QtQuick
import QtQuick.Effects

// macOS-style toggle: accent track when on, white knob always, knob stretches while pressed.
Item {
    id: root
    property bool checked: false
    signal toggled()
    implicitWidth: 38
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.alpha(Theme.fg, 0.18)
        Behavior on color { ColorAnimation { duration: 180 } }
    }
    Rectangle {
        id: knob
        y: 2
        height: parent.height - 4
        width: area.pressed ? height + 4 : height
        radius: height / 2
        x: root.checked ? parent.width - width - 2 : 2
        color: "#ffffff"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.30)
            shadowBlur: 0.3
            shadowVerticalOffset: 1
        }
        Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
