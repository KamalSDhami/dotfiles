import QtQuick
import "../common"

// Body of a modal sheet: title, content, buttons at the bottom right.
Column {
    id: root
    property string title
    property string message
    property alias buttons: row.data
    default property alias content: inner.data
    width: 380
    spacing: 12
    Label { width: parent.width; text: root.title; font.pixelSize: 15; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
    Label { visible: root.message !== ""; width: parent.width; text: root.message; wrapMode: Text.WordWrap; color: Theme.fgDim; font.pixelSize: 12 }
    Column { id: inner; width: parent.width; spacing: 10; visible: children.length > 0 }
    Item {
        width: parent.width
        height: 30
        Row { id: row; anchors.right: parent.right; height: parent.height; spacing: 8 }
    }
}
