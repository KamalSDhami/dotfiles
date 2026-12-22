import QtQuick
import "../common"

// A short to-do list kept in widgets.json. Click the circle to complete; type to add.
Item {
    id: root
    required property var host
    readonly property int room: Math.max(0, Math.floor((height - 76) / 24))
    property int completing: -1

    Timer {
        id: finish
        interval: 700
        onTriggered: { Store.completeReminder(root.completing); root.completing = -1 }
    }

    Label { x: 16; y: 12; height: 22; text: "Reminders"; color: Theme.accent; font.pixelSize: 14; font.weight: Font.Bold }
    Label { x: parent.width - width - 16; y: 12; height: 22; text: Store.reminders.length; font.pixelSize: 18; font.weight: Font.Bold }

    Column {
        x: 16; y: 40
        width: parent.width - 32
        Repeater {
            model: Store.reminders.slice(0, root.room)
            Item {
                id: row
                required property string modelData
                required property int index
                readonly property bool done: root.completing === index
                width: parent.width
                height: 24
                Rectangle {
                    id: circle
                    y: 4
                    width: 16; height: 16; radius: 8
                    color: "transparent"
                    border.width: 1.5
                    border.color: row.done ? Theme.accent : Theme.fgFaint
                    Rectangle { anchors.centerIn: parent; width: 10; height: 10; radius: 5; visible: row.done; color: Theme.accent }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5
                        cursorShape: Qt.PointingHandCursor
                        enabled: root.completing < 0
                        onClicked: { root.completing = row.index; finish.start() }
                    }
                }
                Label {
                    x: 26; height: parent.height
                    width: parent.width - 26
                    text: row.modelData
                    elide: Text.ElideRight
                    opacity: row.done ? 0.45 : 1
                    font.strikeout: row.done
                }
            }
        }
    }
    Label {
        x: 16; y: 40
        height: 24
        visible: Store.reminders.length === 0
        text: "Nothing to do"
        color: Theme.fgDim
    }
    Label {
        x: parent.width - width - 16; y: parent.height - 30
        visible: Store.reminders.length > root.room && root.host.size === "l"
        height: 20
        text: "+" + (Store.reminders.length - root.room) + " more"
        color: Theme.fgFaint
        font.pixelSize: 11
    }

    Item {
        x: 16; y: parent.height - 32
        width: parent.width - 32
        height: 24
        Icon { anchors.verticalCenter: parent.verticalCenter; x: 1; name: "plus-circle"; size: 15; color: entry.activeFocus ? Theme.accent : Theme.fgFaint }
        TextInput {
            id: entry
            x: 26
            width: parent.width - 26 - (root.host.size === "l" && Store.reminders.length > root.room ? 56 : 0)
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            selectionColor: Theme.accent
            activeFocusOnPress: true
            onAccepted: { Store.addReminder(text); text = "" }
            Keys.onEscapePressed: { text = ""; focus = false }
            Label { visible: entry.text === ""; height: parent.height; text: "New Reminder"; color: Theme.fgFaint }
        }
    }
}
