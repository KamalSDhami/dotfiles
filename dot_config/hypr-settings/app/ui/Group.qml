import QtQuick
import "../common"
import "."

// Inset grouped card with an optional heading and footnote. Rows draw their own separators.
Column {
    id: root
    property string title
    property string footer
    property alias trailing: head.data
    default property alias content: inner.data
    width: parent ? parent.width : 400
    spacing: 7

    Item {
        visible: root.title !== ""
        width: parent.width
        height: visible ? 20 : 0
        Label { x: 4; height: parent.height; text: root.title; font.weight: Font.DemiBold; color: Theme.fg }
        Row { id: head; anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter; spacing: 8 }
    }
    Rectangle {
        width: parent.width
        height: inner.implicitHeight
        opacity: height > 0 ? 1 : 0
        radius: 14
        color: Theme.alpha(Theme.fg, 0.065)
        border.width: 1
        border.color: Theme.alpha(Theme.fg, 0.08)
        Column { id: inner; width: parent.width }
    }
    Note { visible: root.footer !== ""; text: root.footer }
}
