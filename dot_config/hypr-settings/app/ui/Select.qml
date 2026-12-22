import QtQuick
import "../common"
import "."

// Pop-up button. options: [{ id, label }]
Pressable {
    id: root
    property var options: []
    property var current
    property string placeholder: ""
    signal picked(var id)
    readonly property var chosen: options.find(o => o.id === current)
    implicitWidth: label.implicitWidth + 36
    implicitHeight: 26
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    onClicked: Popups.openMenu({ anchor: root, options: options, current: current, pick: id => root.picked(id) })

    Rectangle { anchors.fill: parent; radius: height / 2; color: Theme.alpha(Theme.fg, root.hovered ? 0.18 : 0.11) }
    Label {
        id: label
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.chosen ? root.chosen.label : root.placeholder
        font.pixelSize: 12
    }
    Icon { anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter; name: "caret-down"; size: 11; color: Theme.fgDim; bold: true }
}
