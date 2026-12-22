import QtQuick
import "../common"
import "."

// Bottom of a page: undo every change made in these sections.
Item {
    id: root
    property var sections: []
    readonly property bool dirty: sections.some(s => Store.changed(s))
    width: parent ? parent.width : 400
    height: 28
    Btn {
        anchors.right: parent.right
        text: "Reset to Defaults"
        active: root.dirty
        onClicked: { for (const s of root.sections) if (Store.changed(s)) Store.reset(s) }
    }
}
