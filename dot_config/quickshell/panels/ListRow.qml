import QtQuick
import "../common"

// One row in a Control Center list: glyph disc, title, subtitle, trailing slot.
Item {
    id: root
    property string glyph
    property bool glyphOn: false
    property string title
    property string subtitle
    property color subtitleColor: Theme.fgDim
    property bool checked: false
    property bool busy: false
    property bool dim: false
    property alias hovered: press.hovered
    default property alias trailing: trailingSlot.data
    signal clicked()
    width: parent ? parent.width : 300
    height: 40

    Pressable {
        id: press
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        pressScale: 0.985
        onClicked: root.clicked()
        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusRow + 2
            color: press.pressed ? Theme.pressFill : press.hovered ? Theme.hoverFill : "transparent"
            Behavior on color { ColorAnimation { duration: 110 } }
        }
    }
    Rectangle {
        id: disc
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        width: 28; height: 28; radius: 14
        color: root.glyphOn ? "#ffffff" : Theme.alpha(Theme.fg, 0.16)
        Behavior on color { ColorAnimation { duration: 180 } }
        Icon {
            anchors.centerIn: parent
            name: root.glyph
            size: 15
            color: root.glyphOn ? Theme.accent : Theme.fg
            opacity: root.dim ? 0.55 : 1
        }
    }
    Column {
        anchors.left: disc.right
        anchors.leftMargin: 10
        anchors.right: trailingSlot.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        Label {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            font.weight: Font.Medium
            opacity: root.dim ? 0.7 : 1
        }
        Label {
            visible: root.subtitle !== ""
            width: parent.width
            height: visible ? implicitHeight : 0
            text: root.subtitle
            elide: Text.ElideRight
            color: root.subtitleColor
            font.pixelSize: 12
        }
    }
    Row {
        id: trailingSlot
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        Spinner { visible: root.busy; running: root.busy; anchors.verticalCenter: parent.verticalCenter }
        Icon { visible: root.checked; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 15; bold: true; color: Theme.accent }
    }
}
