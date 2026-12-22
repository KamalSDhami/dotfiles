import QtQuick
import "../common"

// Analog clock face without a second hand, so it repaints once a minute. Light dial by day, dark at night.
Rectangle {
    id: face
    property date time: new Date()
    readonly property bool day: time.getHours() >= 6 && time.getHours() < 18
    readonly property color ink: day ? "#1c1c1e" : "#ffffff"
    width: 100
    height: width
    radius: width / 2
    color: day ? Theme.alpha(Theme.fg, 0.92) : Qt.rgba(0, 0, 0, 0.45)
    antialiasing: true

    Repeater {
        model: 12
        Label {
            required property int index
            readonly property real a: (index + 1) * Math.PI / 6
            visible: face.width >= 100 || (index + 1) % 3 === 0
            x: face.width / 2 + Math.sin(a) * face.width * 0.39 - width / 2
            y: face.height / 2 - Math.cos(a) * face.width * 0.39 - height / 2
            text: index + 1
            color: face.ink
            font.pixelSize: face.width >= 100 ? 11 : 9
            font.weight: Font.DemiBold
        }
    }
    Rectangle {
        x: face.width / 2 - width / 2
        y: face.height / 2 - height
        width: Math.max(2.5, face.width * 0.036)
        height: face.width * 0.24
        radius: width / 2
        color: face.ink
        antialiasing: true
        transform: Rotation {
            origin.x: Math.max(2.5, face.width * 0.036) / 2
            origin.y: face.width * 0.24
            angle: (face.time.getHours() % 12) * 30 + face.time.getMinutes() * 0.5
        }
    }
    Rectangle {
        x: face.width / 2 - width / 2
        y: face.height / 2 - height
        width: Math.max(2, face.width * 0.024)
        height: face.width * 0.34
        radius: width / 2
        color: face.ink
        antialiasing: true
        transform: Rotation {
            origin.x: Math.max(2, face.width * 0.024) / 2
            origin.y: face.width * 0.34
            angle: face.time.getMinutes() * 6
        }
    }
    Rectangle {
        anchors.centerIn: parent
        width: Math.max(6, face.width * 0.07)
        height: width
        radius: width / 2
        color: Theme.accent
    }
}
