import QtQuick

// Control Center / notification surface: soft vertical gradient, hairline edge. Optional tint when `on`.
Item {
    id: root
    property real radius: Theme.radiusCard
    property bool hovered: false
    default property alias content: inner.data

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        border.width: 1
        border.color: Theme.alpha(Theme.fg, root.hovered ? 0.2 : 0.12)
        gradient: Gradient {
            GradientStop { position: 0; color: root.hovered ? Theme.alpha(Theme.fg, 0.17) : Theme.cardTop }
            GradientStop { position: 1; color: root.hovered ? Theme.alpha(Theme.fg, 0.12) : Theme.card }
        }
        Behavior on border.color { ColorAnimation { duration: 150 } }
    }
    Item { id: inner; anchors.fill: parent }
}
