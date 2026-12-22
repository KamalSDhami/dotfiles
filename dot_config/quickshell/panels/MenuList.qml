import QtQuick
import "../common"
import "../services"

// A macOS-style menu: 24 px rows, accent highlight on hover, check column, shortcut column,
// one level of submenu that flies out to the right.
Glass {
    id: root
    property var model: []
    property int cursor: -1
    property int subIndex: -1
    property bool isSub: false
    signal activated(var item)

    radius: Theme.radiusMenu
    fill: Theme.glassHigh
    elevation: 1

    FontMetrics { id: fm; font.family: Theme.fontFamily; font.pixelSize: 13 }
    FontMetrics { id: fmS; font.family: Theme.fontFamily; font.pixelSize: 12 }

    readonly property real textInset: model.some(it => !!it.checked) ? 22 : 10
    readonly property real contentWidth: {
        let w = 0
        for (const it of model) {
            if (it.sep) continue
            const l = fm.advanceWidth(it.label || "")
            const s = it.shortcut ? 28 + fmS.advanceWidth(it.shortcut) : (it.sub ? 24 : 0)
            w = Math.max(w, l + s)
        }
        return Math.ceil(w) + textInset + 26
    }
    readonly property real contentHeight: {
        let h = 10
        for (const it of model) h += it.sep ? 11 : 24
        return h
    }
    implicitWidth: Math.max(isSub ? 150 : 200, contentWidth)
    implicitHeight: contentHeight

    function rowY(index) {
        let y = 5
        for (let i = 0; i < index; i++) y += model[i].sep ? 11 : 24
        return y
    }
    function selectable(i) { const it = model[i]; return it && !it.sep && !it.disabled }
    function move(dir) {
        if (model.length === 0) return
        let i = cursor
        for (let n = 0; n < model.length; n++) {
            i = (i + dir + model.length) % model.length
            if (selectable(i)) { cursor = i; subIndex = -1; return }
        }
    }
    function activateCursor() {
        if (cursor < 0 || !selectable(cursor)) return
        const it = model[cursor]
        if (it.sub) { subIndex = cursor; return }
        root.activated(it)
    }

    Column {
        x: 5
        y: 5
        width: parent.width - 10
        Repeater {
            model: root.model
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool sep: !!modelData.sep
                readonly property bool lit: !sep && !modelData.disabled && (root.cursor === index || (!!modelData.sub && root.subIndex === index))
                width: parent.width
                height: sep ? 11 : 24

                Rectangle {
                    visible: row.sep
                    anchors.verticalCenter: parent.verticalCenter
                    x: 8
                    width: parent.width - 16
                    height: 1
                    color: Theme.hairline
                }
                Rectangle {
                    visible: !row.sep
                    anchors.fill: parent
                    radius: Theme.radiusMenuRow
                    color: row.lit ? Theme.accent : "transparent"
                }
                Icon {
                    visible: !row.sep && !!row.modelData.checked
                    x: 7
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: 12
                    color: row.lit ? Theme.accentFg : Theme.fg
                }
                Label {
                    visible: !row.sep
                    x: root.textInset
                    width: parent.width - root.textInset - (row.modelData.shortcut ? 0 : row.modelData.sub ? 22 : 10)
                    height: parent.height
                    text: row.modelData.label || ""
                    elide: Text.ElideRight
                    color: row.modelData.disabled ? Theme.fgFaint : row.lit ? Theme.accentFg : row.modelData.danger ? Theme.error : Theme.fg
                }
                Label {
                    visible: !row.sep && !!row.modelData.shortcut
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    height: parent.height
                    text: row.modelData.shortcut || ""
                    font.pixelSize: 12
                    color: row.lit ? Theme.alpha(Theme.accentFg, 0.75) : Theme.fgFaint
                }
                Icon {
                    visible: !row.sep && !!row.modelData.sub
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    name: "caret-right"
                    size: 11
                    color: row.lit ? Theme.accentFg : Theme.fgDim
                }
                MouseArea {
                    visible: !row.sep
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        if (row.modelData.disabled) return
                        root.cursor = row.index
                        root.subIndex = row.modelData.sub ? row.index : -1
                    }
                    onClicked: {
                        if (row.modelData.disabled) return
                        if (row.modelData.sub) root.subIndex = row.index
                        else root.activated(row.modelData)
                    }
                }
            }
        }
    }

    Loader {
        id: subLoader
        active: !root.isSub && root.subIndex >= 0 && !!root.model[root.subIndex] && !!root.model[root.subIndex].sub
        x: root.width - 4
        y: root.rowY(Math.max(0, root.subIndex)) - 5
        source: "MenuList.qml"
        onLoaded: {
            item.isSub = true
            item.cursor = 0
            item.model = Qt.binding(() => root.model[root.subIndex] ? root.model[root.subIndex].sub : [])
            item.activated.connect(it => root.activated(it))
        }
    }
}
