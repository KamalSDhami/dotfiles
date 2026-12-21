import QtQuick

// Rounded translucent panel: dark outer ring, light inner hairline.
// Hyprland blurs what is behind it (layer rule on the "qs-" namespaces).
Item {
    id: root
    property real radius: Theme.radiusPanel
    property color fill: Theme.glass
    default property alias content: inner.data

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.38)
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.fill
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    Item { id: inner; anchors.fill: parent }
}
