import QtQuick
import "../common"

// Control Center capsule (macOS Tahoe). The disc toggles (solid white with an accent glyph when on);
// the rest of the capsule opens its page. Without a page (`hasPage: false`) the whole capsule toggles.
Item {
    id: root
    property string glyph
    property string title
    property string subtitle
    property bool on: false
    property bool available: true
    property bool hasPage: true
    property bool busy: false
    signal toggled()
    signal opened()
    implicitHeight: Theme.tileHeight
    opacity: available ? 1 : 0.45

    Pressable {
        id: body
        anchors.fill: parent
        enabled: root.available
        pressScale: 0.98
        onClicked: root.hasPage ? root.opened() : root.toggled()
        Card { anchors.fill: parent; radius: height / 2; hovered: body.hovered }
    }

    Pressable {
        id: disc
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: root.height - 16
        height: width
        enabled: root.available
        pressScale: 0.92
        onClicked: root.toggled()
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.on ? "#ffffff" : Theme.alpha(Theme.fg, disc.hovered && root.hasPage ? 0.26 : 0.18)
            Behavior on color { ColorAnimation { duration: 180 } }
        }
        Icon {
            anchors.centerIn: parent
            name: root.glyph
            size: 21
            filled: root.on
            color: root.on ? Theme.accent : Theme.fg
        }
    }
    Column {
        anchors.left: disc.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: root.hasPage && body.hovered ? 30 : 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0
        Behavior on anchors.rightMargin { NumberAnimation { duration: 140; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Label {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            font.weight: Font.DemiBold
        }
        Label {
            width: parent.width
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.fgDim
            font.pixelSize: 12
        }
    }
    Icon {
        visible: root.hasPage
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        name: "caret-right"
        size: 12
        bold: true
        color: Theme.fgDim
        opacity: body.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
}
