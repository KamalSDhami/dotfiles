import QtQuick
import "../common"
import "../panels"
import "../services"

// Type to search, arrows move, Enter or click copies, Tab switches type, Esc or click outside closes.
ModalOverlay {
    id: panelWin
    name: "clipboard"
    dim: 0.32
    required property var history

    readonly property int columns: 4
    property int index: 0
    property string filter: "all"
    readonly property var filters: {
        const f = [{ id: "all", label: "All" }, { id: "image", label: "Images" }, { id: "text", label: "Text" }, { id: "link", label: "Links" }]
        if (history.items.some(i => i.kind === "file")) f.push({ id: "file", label: "Files" })
        return f
    }
    readonly property var shown: {
        const terms = search.text.toLowerCase().split(/\s+/).filter(t => t)
        return history.items.filter(i => {
            if (filter !== "all" && i.kind !== filter) return false
            const hay = [i.text, i.keywords, i.source, i.kind, i.size].join(" ").toLowerCase()
            return terms.every(t => hay.includes(t))
        })
    }
    onShownChanged: {
        index = Math.max(0, Math.min(index, shown.length - 1))
        Qt.callLater(reveal_)
    }

    function reveal_() { if (shown.length > 0) grid.positionViewAtIndex(index, GridView.Contain) }
    function select(i) {
        index = Math.max(0, Math.min(shown.length - 1, i))
        reveal_()
    }
    function move(dx, dy) {
        const i = index + dx + dy * columns
        if (dy > 0 && i >= shown.length && Math.floor(index / columns) < Math.floor((shown.length - 1) / columns)) select(shown.length - 1)
        else if (i >= 0 && i < shown.length) select(i)
    }
    function setFilter(id) { filter = id; select(0) }
    function cycleFilter(dir) {
        const i = filters.findIndex(f => f.id === filter)
        setFilter(filters[(i + dir + filters.length) % filters.length].id)
    }
    function copy(i) { if (i >= 0 && i < shown.length) history.copy(shown[i]) }

    function handleKey(key, modifiers) {
        const ctrl = modifiers & Qt.ControlModifier
        switch (key) {
        case Qt.Key_Return: case Qt.Key_Enter: copy(index); return true
        case Qt.Key_Left: if (ctrl) return false; move(-1, 0); return true
        case Qt.Key_Right: if (ctrl) return false; move(1, 0); return true
        case Qt.Key_Up: move(0, -1); return true
        case Qt.Key_Down: move(0, 1); return true
        case Qt.Key_PageUp: select(index - columns * 3); return true
        case Qt.Key_PageDown: select(index + columns * 3); return true
        case Qt.Key_Tab: cycleFilter(1); return true
        case Qt.Key_Backtab: cycleFilter(-1); return true
        }
        return false
    }

    onActiveChanged: {
        if (!active) return
        history.reload()
        search.text = ""
        filter = "all"
        select(0)
        Qt.callLater(search.forceActiveFocus)
    }

    Item {
        id: panel
        anchors.centerIn: parent
        width: Math.min(920, panelWin.width - 80)
        height: Math.min(580, panelWin.height - 90)
        scale: 0.97 + 0.03 * (Theme.reduceMotion ? 1 : panelWin.reveal)
        // swallow clicks so they do not reach the closing scrim
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Glass { anchors.fill: parent; radius: Theme.radiusSheet; fill: Theme.glassHigh }

        // ---- header: search + type filter ----
        Rectangle {
            id: searchBox
            x: 18; y: 18
            width: parent.width - chips.width - 48
            height: 36
            radius: 18
            color: Theme.alpha(Theme.fg, 0.08)
            border.width: 1
            border.color: Theme.hairline
            Icon { id: glass; x: 13; anchors.verticalCenter: parent.verticalCenter; name: "magnifying-glass"; size: 15; color: Theme.fgDim }
            TextInput {
                id: search
                anchors.left: glass.right
                anchors.leftMargin: 9
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: Theme.fg
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentFg
                font.family: Theme.fontFamily
                font.pixelSize: 14
                onTextEdited: panelWin.select(0)
                Keys.onPressed: e => { if (panelWin.handleKey(e.key, e.modifiers)) e.accepted = true }
                Label {
                    anchors.fill: parent
                    visible: search.text === ""
                    text: "Search clipboard"
                    color: Theme.fgDim
                    font.pixelSize: 14
                }
            }
        }
        Rectangle {
            id: chips
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 18
            width: chipRow.width + 6
            height: 36
            radius: 18
            color: Theme.alpha(Theme.fg, 0.06)
            Row {
                id: chipRow
                x: 3; y: 3
                spacing: 2
                Repeater {
                    model: panelWin.filters
                    delegate: Pressable {
                        id: chip
                        required property var modelData
                        readonly property bool sel: modelData.id === panelWin.filter
                        width: chipText.implicitWidth + 24
                        height: 30
                        pressScale: 0.95
                        onClicked: panelWin.setFilter(modelData.id)
                        Rectangle {
                            anchors.fill: parent
                            radius: 15
                            color: chip.sel ? Theme.accent : chip.hovered ? Theme.hoverFill : "transparent"
                        }
                        Label {
                            id: chipText
                            anchors.centerIn: parent
                            text: chip.modelData.label
                            color: chip.sel ? Theme.accentFg : Theme.fg
                            font.weight: chip.sel ? Font.DemiBold : Font.Medium
                        }
                    }
                }
            }
        }

        // ---- grid ----
        GridView {
            id: grid
            x: 12
            y: 64
            width: parent.width - 24
            height: parent.height - y - 14
            clip: true
            cellWidth: Math.floor(width / panelWin.columns)
            cellHeight: 152
            model: panelWin.shown
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height
            delegate: ClipCard {
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                item: modelData
                selected: index === panelWin.index
                onHovered: panelWin.index = index
                onClicked: panelWin.copy(index)
            }
        }

        // ---- empty ----
        Column {
            anchors.centerIn: grid
            spacing: 6
            visible: panelWin.history.loaded && panelWin.shown.length === 0
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: 15
                font.weight: Font.DemiBold
                text: panelWin.history.error ? "Cannot read Vicinae's history"
                    : search.text ? "No matches"
                    : panelWin.history.items.length === 0 ? "Nothing to show yet" : "Nothing of this type"
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, grid.width - 40)
                elide: Text.ElideRight
                color: Theme.fgDim
                text: panelWin.history.error ? panelWin.history.error
                    : search.text ? "Try fewer words or another type"
                    : panelWin.history.encrypted > 0 ? "Vicinae encrypts its history, so it stays hidden here"
                    : "Copy something and it appears here"
            }
        }
    }
}
