import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// SUPER+W: thumbnail grid of ~/Pictures/Wallpapers with mood tabs.
// Arrows move, Enter applies, Tab switches mood, Escape closes.
PanelWindow {
    id: win
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    readonly property bool active: Ui.open === "wallpaper" && onThisScreen
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.active ? 160 : 100
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
    }

    visible: active || reveal > 0.001
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // ---- state ----
    property string tab: "all"
    readonly property bool hasRoot: Wallpapers.items.some(w => w.mood === "")
    readonly property var tabs: {
        const t = ["all"]
        for (const m of Wallpapers.moods) t.push(m)
        if (hasRoot && Wallpapers.moods.length > 0) t.push("root")
        return t
    }
    readonly property var shown: Wallpapers.items.filter(w => tab === "all" || (tab === "root" ? w.mood === "" : w.mood === tab))
    readonly property int columns: 4
    property int index: 0

    function tabLabel(t) { return t === "all" ? "All" : t === "root" ? "Unsorted" : t.charAt(0).toUpperCase() + t.slice(1) }
    function tabCount(t) { return Wallpapers.items.filter(w => t === "all" || (t === "root" ? w.mood === "" : w.mood === t)).length }
    function selectCurrent() {
        const i = shown.findIndex(w => w.path === Wallpapers.current)
        index = i >= 0 ? i : 0
        grid.positionViewAtIndex(index, GridView.Contain)
    }
    function setTab(t) { tab = t; index = 0; selectCurrent() }
    function cycleTab(dir) {
        const i = tabs.indexOf(tab)
        setTab(tabs[(i + dir + tabs.length) % tabs.length])
    }
    function apply(i) {
        if (i < 0 || i >= shown.length) return
        Wallpapers.apply(shown[i].path)
        Ui.close()
    }
    function move(dx, dy) {
        if (shown.length === 0) return
        let i = index + dx + dy * columns
        if (dy !== 0 && (i < 0 || i >= shown.length)) i = index
        index = Math.max(0, Math.min(shown.length - 1, i))
        grid.positionViewAtIndex(index, GridView.Contain)
    }

    onActiveChanged: {
        if (active) {
            Wallpapers.reload()
            tab = "all"
            selectCurrent()
            keys.forceActiveFocus()
        }
    }
    Connections {
        target: Wallpapers
        function onItemsChanged() { if (win.active) win.selectCurrent() }
    }

    // scrim
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.42 * win.reveal)
        MouseArea { anchors.fill: parent; onPressed: Ui.close() }
    }

    Item {
        id: keys
        focus: true
        Keys.onPressed: e => {
            switch (e.key) {
            case Qt.Key_Escape: Ui.close(); break
            case Qt.Key_Return: case Qt.Key_Enter: win.apply(win.index); break
            case Qt.Key_Left: win.move(-1, 0); break
            case Qt.Key_Right: win.move(1, 0); break
            case Qt.Key_Up: win.move(0, -1); break
            case Qt.Key_Down: win.move(0, 1); break
            case Qt.Key_Home: win.index = 0; grid.positionViewAtIndex(0, GridView.Contain); break
            case Qt.Key_End: win.index = Math.max(0, win.shown.length - 1); grid.positionViewAtIndex(win.index, GridView.Contain); break
            case Qt.Key_Tab: win.cycleTab(1); break
            case Qt.Key_Backtab: win.cycleTab(-1); break
            case Qt.Key_R: Wallpapers.random(win.tab === "all" ? "" : win.tab); Ui.close(); break
            default: return
            }
            e.accepted = true
        }
    }

    Item {
        id: panel
        width: Math.min(980, win.width - 80)
        readonly property real wanted: 60 + Math.max(1, Math.ceil(win.shown.length / win.columns)) * grid.cellHeight + 64
        height: Math.min(win.height - 90, Math.max(wanted, 300))
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        anchors.centerIn: parent
        opacity: win.reveal
        scale: 0.97 + 0.03 * win.reveal
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Glass { anchors.fill: parent; radius: 22; fill: Theme.alpha(Theme.surfaceContainer, 0.84) }

        // ---- header: mood tabs ----
        Row {
            id: tabRow
            x: 20
            y: 16
            spacing: 4
            Repeater {
                model: win.tabs
                delegate: Pressable {
                    id: chip
                    required property string modelData
                    readonly property bool sel: modelData === win.tab
                    width: label.implicitWidth + 26
                    height: 30
                    pressScale: 0.95
                    onClicked: win.setTab(modelData)
                    Rectangle {
                        anchors.fill: parent
                        radius: 15
                        color: chip.sel ? Theme.primary : chip.hovered ? Theme.hoverFill : "transparent"
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: win.tabLabel(chip.modelData)
                        color: chip.sel ? Theme.primaryFg : Theme.fg
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: chip.sel ? Font.DemiBold : Font.Medium
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                }
            }
        }
        Pressable {
            id: shuffle
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 16
            width: shuffleRow.width + 24
            height: 30
            onClicked: { Wallpapers.random(win.tab === "all" ? "" : win.tab); Ui.close() }
            Rectangle {
                anchors.fill: parent
                radius: 15
                color: shuffle.pressed ? Theme.pressFill : shuffle.hovered ? Theme.hoverFill : Theme.alpha(Theme.fg, 0.08)
                Behavior on color { ColorAnimation { duration: 150 } }
            }
            Row {
                id: shuffleRow
                anchors.centerIn: parent
                spacing: 6
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "status/media-playlist-shuffle-symbolic"; size: 14 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Surprise me"
                    color: Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }
        }

        // ---- grid ----
        GridView {
            id: grid
            x: 12
            y: 60
            width: parent.width - 24
            height: parent.height - y - 46
            clip: true
            cellWidth: Math.floor(width / win.columns)
            cellHeight: Math.round(cellWidth * 0.5625) + 36
            model: win.shown
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height

            delegate: Item {
                id: cell
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                readonly property bool sel: index === win.index
                readonly property bool isCurrent: modelData.path === Wallpapers.current

                Item {
                    id: card
                    anchors.fill: parent
                    anchors.margins: 8
                    scale: ma.pressed ? 0.97 : cell.sel ? 1.025 : 1
                    Behavior on scale { SpringAnimation { spring: 5; damping: 0.5; epsilon: 0.002 } }

                    Item {
                        id: thumbBox
                        width: parent.width
                        height: Math.round(width * 0.5625)
                        Image {
                            id: img
                            anchors.fill: parent
                            source: "file://" + cell.modelData.thumb
                            sourceSize: Qt.size(480, 270)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            visible: false
                        }
                        Item {
                            id: mask
                            anchors.fill: parent
                            layer.enabled: true
                            visible: false
                            Rectangle { anchors.fill: parent; radius: 12 }
                        }
                        Rectangle { anchors.fill: parent; radius: 12; color: Theme.alpha(Theme.fg, 0.08) }
                        MultiEffect {
                            anchors.fill: parent
                            source: img
                            maskEnabled: true
                            maskSource: mask
                            opacity: img.status === Image.Ready ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 200 } }
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: cell.sel ? 3 : 1
                            border.color: cell.sel ? Theme.primary : Theme.hairlineStrong
                            Behavior on border.color { ColorAnimation { duration: 120 } }
                        }
                        Rectangle {
                            visible: cell.isCurrent
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 7
                            width: 20; height: 20; radius: 10
                            color: Theme.primary
                            Icon { anchors.centerIn: parent; name: "actions/object-select-symbolic"; size: 12; color: Theme.primaryFg }
                        }
                    }
                    Text {
                        y: thumbBox.height + 7
                        width: parent.width
                        text: cell.modelData.name
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        color: cell.sel ? Theme.fg : Theme.fgDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: cell.sel ? Font.DemiBold : Font.Normal
                    }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: win.index = cell.index
                    onClicked: win.apply(cell.index)
                }
            }
        }

        // ---- empty / loading ----
        Column {
            anchors.centerIn: grid
            spacing: 6
            visible: win.shown.length === 0
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Wallpapers.loading ? "Preparing previews…" : "No wallpapers in " + win.tabLabel(win.tab)
                color: Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !Wallpapers.loading
                text: win.tab === "all" || win.tab === "root" ? "Put images in ~/Pictures/Wallpapers" : "Move images into ~/Pictures/Wallpapers/" + win.tab
                color: Theme.fgDim
                font.family: Theme.fontFamily
                font.pixelSize: 13
            }
        }

        // ---- footer: key hints ----
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 18
            Repeater {
                model: [
                    { k: "← ↑ ↓ →", t: "Browse" },
                    { k: "↵", t: "Apply" },
                    { k: "⇥", t: "Mood" },
                    { k: "R", t: "Random" },
                    { k: "esc", t: "Close" }
                ]
                delegate: Row {
                    required property var modelData
                    spacing: 6
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: keyText.implicitWidth + 12
                        height: 20
                        radius: 6
                        color: Theme.alpha(Theme.fg, 0.1)
                        Text {
                            id: keyText
                            anchors.centerIn: parent
                            text: modelData.k
                            color: Theme.fg
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.t
                        color: Theme.fgDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
