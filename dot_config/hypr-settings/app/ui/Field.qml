import QtQuick
import "../common"

// Pill text field.
Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property string placeholder
    property bool secret: false
    property int inset: 11
    signal accepted()
    implicitWidth: 240
    implicitHeight: 30
    radius: 10
    color: Theme.alpha(Theme.fg, 0.09)
    border.width: 1
    border.color: input.activeFocus ? Theme.accent : Theme.alpha(Theme.fg, 0.14)
    function focus_() { input.forceActiveFocus() }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: root.inset
        anchors.rightMargin: 11
        verticalAlignment: TextInput.AlignVCenter
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "•"
        color: Theme.fg
        selectionColor: Theme.accent
        selectedTextColor: Theme.accentFg
        font.family: Theme.fontFamily
        font.pixelSize: 13
        clip: true
        selectByMouse: true
        onAccepted: root.accepted()
    }
    Label {
        visible: input.text === ""
        x: root.inset
        height: parent.height
        text: root.placeholder
        color: Theme.fgFaint
    }
}
