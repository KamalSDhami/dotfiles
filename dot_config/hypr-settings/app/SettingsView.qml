import QtQuick
import Quickshell
import "common"
import "ui"

// The whole window: sidebar with search, header with back/forward, the current page, menus and sheets.
FocusScope {
    id: root
    focus: true
    signal closeRequested()

    readonly property int sideW: 224
    readonly property var found: query.text.trim() ? Nav.search(query.text.trim()) : []
    readonly property bool searching: query.text.trim() !== ""
    function fileFor(id) { return "pages/" + id.charAt(0).toUpperCase() + id.slice(1) + "Page.qml" }

    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape) {
            if (Popups.menu || Popups.sheet) Popups.close()
            else if (searching) query.text = ""
            else return
        } else if (e.modifiers & Qt.ControlModifier && (e.key === Qt.Key_W || e.key === Qt.Key_Q)) root.closeRequested()
        else if (e.modifiers & Qt.ControlModifier && e.key === Qt.Key_F) query.focus_()
        else if (e.modifiers & Qt.AltModifier && e.key === Qt.Key_Left) Nav.goBack()
        else if (e.modifiers & Qt.AltModifier && e.key === Qt.Key_Right) Nav.goForward()
        else return
        e.accepted = true
    }
    Connections { target: Nav; function onPageChanged() { Popups.close(); root.forceActiveFocus(); fade.restart() } }

    Rectangle { width: root.sideW; height: parent.height; color: Theme.alpha(Theme.glassBase, Theme.solidSurfaces ? 0.98 : 0.56) }
    Rectangle { x: root.sideW; width: parent.width - x; height: parent.height; color: Theme.alpha(Theme.glassBase, Theme.solidSurfaces ? 0.99 : 0.80) }
    Rectangle { x: root.sideW; width: 1; height: parent.height; color: Theme.hairline }
    MouseArea { anchors.fill: parent; onPressed: root.forceActiveFocus() }

    // ---------------- sidebar ----------------
    Item {
        width: root.sideW
        height: parent.height

        Field {
            id: query
            x: 10; y: 11
            width: parent.width - 20
            radius: 15
            placeholder: "Search"
            inset: 31
            onAccepted: if (root.found.length) { Nav.go(root.found[0].page); query.text = "" }
            Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "magnifying-glass"; size: 13; color: Theme.fgDim }
        }

        Flickable {
            x: 10; y: 52
            width: parent.width - 20
            height: parent.height - y - 8
            contentHeight: side.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: side
                width: parent.width
                visible: !root.searching
                Repeater {
                    model: Nav.pages
                    delegate: Item {
                        id: nav
                        required property var modelData
                        required property int index
                        readonly property bool on: Nav.page === modelData.id
                        readonly property bool gap: index > 0 && Nav.pages[index - 1].group !== modelData.group
                        width: side.width
                        height: 34 + (gap ? 12 : 0)
                        Pressable {
                            y: nav.gap ? 12 : 0
                            width: parent.width
                            height: 34
                            pressScale: 0.98
                            onClicked: Nav.go(nav.modelData.id)
                            Rectangle { anchors.fill: parent; radius: 10; color: nav.on ? Theme.accent : parent.hovered ? Theme.hoverFill : "transparent" }
                            Rectangle {
                                x: 7
                                anchors.verticalCenter: parent.verticalCenter
                                width: 22; height: 22; radius: 6
                                color: Theme.alpha(Theme.fg, nav.on ? 0.22 : 0.13)
                                Icon { anchors.centerIn: parent; name: nav.modelData.icon; size: 14; color: Theme.fg }
                            }
                            Label { x: 38; anchors.verticalCenter: parent.verticalCenter; text: nav.modelData.title; color: nav.on ? Theme.accentFg : Theme.fg }
                        }
                    }
                }
            }
            Column {
                width: parent.width
                visible: root.searching
                Repeater {
                    model: root.found
                    delegate: Pressable {
                        required property var modelData
                        width: parent.width
                        height: 40
                        pressScale: 0.98
                        onClicked: { Nav.go(modelData.page); query.text = "" }
                        Rectangle { anchors.fill: parent; radius: 10; color: parent.hovered ? Theme.hoverFill : "transparent" }
                        Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: parent.modelData.icon; size: 14; color: Theme.fgDim }
                        Column {
                            x: 34
                            width: parent.width - 40
                            anchors.verticalCenter: parent.verticalCenter
                            Label { width: parent.width; text: modelData.title; elide: Text.ElideRight; font.pixelSize: 12 }
                            Label { width: parent.width; text: modelData.where; elide: Text.ElideRight; font.pixelSize: 10; color: Theme.fgDim }
                        }
                    }
                }
                Label { visible: root.found.length === 0; x: 10; height: 30; text: "No results"; color: Theme.fgDim }
            }
        }
    }

    // ---------------- detail ----------------
    Item {
        x: root.sideW + 1
        width: parent.width - x
        height: parent.height

        Rectangle {
            id: history
            x: 14; y: 11
            width: 61; height: 30; radius: 15
            color: Theme.alpha(Theme.fg, 0.08)
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.10)
            Pressable {
                width: 30; height: 30
                enabled: Nav.back.length > 0
                onClicked: Nav.goBack()
                Icon { anchors.centerIn: parent; name: "caret-left"; size: 14; bold: true; color: Nav.back.length ? Theme.fg : Theme.fgFaint }
            }
            Rectangle { x: 30; y: 7; width: 1; height: 16; color: Theme.hairlineStrong }
            Pressable {
                x: 31; width: 30; height: 30
                enabled: Nav.forward.length > 0
                onClicked: Nav.goForward()
                Icon { anchors.centerIn: parent; name: "caret-right"; size: 14; bold: true; color: Nav.forward.length ? Theme.fg : Theme.fgFaint }
            }
        }
        Label {
            anchors.left: history.right
            anchors.leftMargin: 12
            anchors.verticalCenter: history.verticalCenter
            text: Nav.page_(Nav.page).title
            font.pixelSize: 16
            font.weight: Font.DemiBold
        }

        Loader {
            id: loader
            y: 52
            width: parent.width
            height: parent.height - y
            source: root.fileFor(Nav.page)
        }
        NumberAnimation { id: fade; target: loader; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }

        Rectangle {
            visible: Store.error !== ""
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width - 40, errorText.implicitWidth + 44)
            height: errorText.implicitHeight + 16
            radius: 16
            color: "#3a1c1c"
            border.width: 1
            border.color: Theme.alpha(Theme.destructive, 0.5)
            Label { id: errorText; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.parent.width - 84); wrapMode: Text.WordWrap; text: Store.error; font.pixelSize: 12 }
            MouseArea { anchors.fill: parent; onClicked: Store.error = "" }
        }
    }

    // ---------------- sheet ----------------
    Rectangle {
        id: scrim
        anchors.fill: parent
        visible: opacity > 0
        opacity: Popups.sheet ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        color: Qt.rgba(0, 0, 0, 0.42)
        MouseArea { anchors.fill: parent; hoverEnabled: true; onWheel: w => w.accepted = true }
        Glass {
            anchors.centerIn: parent
            width: sheetLoader.width + 36
            height: sheetLoader.height + 36
            radius: 20
            elevation: 2
            fill: "#f2252528"
            scale: Popups.sheet ? 1 : 0.97
            Behavior on scale { NumberAnimation { duration: Theme.reduceMotion ? 0 : 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Loader { id: sheetLoader; x: 18; y: 18; sourceComponent: Popups.sheet }
        }
    }

    // ---------------- pop-up menu ----------------
    MouseArea {
        anchors.fill: parent
        visible: !!Popups.menu
        hoverEnabled: true
        onPressed: Popups.close()
        onWheel: w => w.accepted = true

        Glass {
            id: menu
            readonly property var m: Popups.menu
            readonly property var at: m && m.anchor ? m.anchor.mapToItem(root, 0, 0) : Qt.point(0, 0)
            readonly property real wanted: m ? m.options.length * 28 + 10 : 0
            width: 190
            height: Math.min(wanted, 290)
            x: m ? Math.max(8, Math.min(root.width - width - 8, at.x + m.anchor.width - width)) : 0
            y: !m ? 0 : at.y + m.anchor.height + 4 + height < root.height - 8 ? at.y + m.anchor.height + 4 : Math.max(8, at.y - height - 4)
            radius: Theme.radiusMenu
            elevation: 1
            fill: "#f22c2c30"
            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: menu.m ? menu.m.options : []
                delegate: Item {
                    required property var modelData
                    width: list.width
                    height: 28
                    Rectangle { anchors.fill: parent; radius: Theme.radiusMenuRow; color: hit.containsMouse ? Theme.accent : "transparent" }
                    Icon { x: 6; anchors.verticalCenter: parent.verticalCenter; visible: !!menu.m && menu.m.current === modelData.id; name: "check"; size: 12; bold: true }
                    Label { x: 24; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; elide: Text.ElideRight; font.pixelSize: 12 }
                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: { const m = menu.m; const id = modelData.id; Popups.close(); m.pick(id) }
                    }
                }
            }
        }
    }
}
