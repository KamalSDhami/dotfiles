import QtQuick
import "../common"

// Label (and detail) on the left, controls on the right.
Item {
    id: root
    property string label
    property string detail
    property color detailColor: Theme.fgDim
    property string icon
    property bool iconOn: false
    property bool clickable: false
    property bool busy: false
    property bool checked: false
    property alias hovered: hover.hovered
    default property alias control: slot.data
    signal clicked()
    width: parent ? parent.width : 400
    height: visible ? Math.max(44, text.implicitHeight + 16) : 0

    Rectangle {
        visible: root.y > 0
        x: root.icon ? 52 : 14
        width: parent.width - x - 14
        height: 1
        color: Theme.alpha(Theme.fg, 0.08)
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        radius: 10
        color: root.clickable && tap.pressed ? Theme.pressFill : root.clickable && hover.hovered ? Theme.alpha(Theme.fg, 0.07) : "transparent"
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    HoverHandler { id: hover; cursorShape: root.clickable ? Qt.PointingHandCursor : undefined }
    MouseArea { id: tap; anchors.fill: parent; enabled: root.clickable; onClicked: root.clicked() }

    Rectangle {
        visible: root.icon !== ""
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 28; height: 28; radius: 14
        color: root.iconOn ? Theme.accent : Theme.alpha(Theme.fg, 0.14)
        Icon { anchors.centerIn: parent; name: root.icon; size: 15; color: root.iconOn ? Theme.accentFg : Theme.fg }
    }
    Column {
        id: text
        x: root.icon ? 52 : 14
        width: parent.width - x - slot.width - 26
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Label { width: parent.width; text: root.label; elide: Text.ElideRight }
        Label {
            visible: root.detail !== ""
            width: parent.width
            text: root.detail
            wrapMode: Text.WordWrap
            font.pixelSize: 11
            color: root.detailColor
        }
    }
    Row {
        id: slot
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        Spinner { visible: root.busy; running: root.busy; anchors.verticalCenter: parent.verticalCenter }
        Icon { visible: root.checked; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 15; bold: true; color: Theme.accent }
    }
}
