import QtQuick
import "../common"

// Scrolling column of groups.
Flickable {
    id: root
    default property alias content: col.data
    contentWidth: width
    contentHeight: col.implicitHeight + 36
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    Column {
        id: col
        x: 22
        y: 6
        width: root.width - 44
        spacing: 18
    }
    Rectangle {
        parent: root
        visible: root.contentHeight > root.height
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: root.visibleArea.yPosition * root.height
        width: 5
        height: root.visibleArea.heightRatio * root.height
        radius: 3
        color: Theme.alpha(Theme.fg, 0.22)
    }
}
