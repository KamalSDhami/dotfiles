import QtQuick

// Rounded translucent surface. Hyprland blurs what is behind it (layer rule on "qs-.*").
// Outer dark ring + inner light hairline + a soft top highlight, so it reads as glass, not a flat box.
Item {
    id: root
    property real radius: Theme.radiusPanel
    property color fill: Theme.glass
    property bool highlight: true
    default property alias content: inner.data

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.34)
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.fill
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.alpha(Theme.fg, 0.05) }
            GradientStop { position: 0.5; color: Theme.alpha(Theme.fg, 0) }
        }
    }
    Rectangle {
        visible: root.highlight
        x: root.radius
        y: 1
        width: parent.width - root.radius * 2
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.5; color: Theme.alpha(Theme.fg, 0.22) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Item { id: inner; anchors.fill: parent }
}
