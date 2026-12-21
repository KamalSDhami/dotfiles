import QtQuick
import Quickshell
import "../common"
import "../services"

// One notification: app icon, title, body, actions. Used for toasts and in the Notification Center.
Item {
    id: root
    required property var n
    property bool inCenter: false
    property bool hoverKeep: false
    readonly property alias hovered: hover.hovered
    signal dismissed()

    width: 360
    implicitHeight: card.height

    readonly property bool live: n ? Notifs.isLive(n.uid) : false
    readonly property var actions: live && n.actionsJson ? JSON.parse(n.actionsJson) : []
    readonly property bool critical: n.urgency === 2

    function ago(t) {
        const s = Math.floor((Date.now() - t) / 1000)
        if (s < 45) return "now"
        if (s < 3600) return Math.max(1, Math.round(s / 60)) + "m ago"
        if (s < 86400) return Qt.formatDateTime(new Date(t), "h:mm AP")
        return Qt.formatDateTime(new Date(t), "d MMM")
    }
    property string timeText: ago(n.time)
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.timeText = root.ago(root.n.time) }

    readonly property string iconSource: {
        if (n.image) return n.image
        const ic = n.appIcon
        if (ic && (ic.charAt(0) === "/" || ic.indexOf("file:") === 0)) return ic
        if (ic) { const p = Quickshell.iconPath(ic, true); if (p) return p }
        const e = n.desktopEntry ? DesktopEntries.heuristicLookup(n.desktopEntry) : (n.appName ? DesktopEntries.heuristicLookup(n.appName) : null)
        if (e && e.icon) { const p = Quickshell.iconPath(e.icon, true); if (p) return p }
        return ""
    }

    HoverHandler { id: hover }

    Item {
        id: card
        width: parent.width
        height: Math.max(64, body.y + body.height + (actionRow.visible ? actionRow.height + 8 : 0) + 12)

        // swipe to dismiss: tracks the pointer 1:1, flicks away past a threshold or velocity
        property real dragX: 0
        x: dragX
        opacity: 1 - Math.min(1, Math.max(0, dragX) / 300)
        Behavior on dragX { enabled: !swipe.pressed; SpringAnimation { spring: 4; damping: 0.55; epsilon: 0.5 } }

        Glass {
            anchors.fill: parent
            radius: 16
            fill: root.inCenter ? Theme.card : Theme.glassHigh
        }

        MouseArea {
            id: swipe
            anchors.fill: parent
            property real startX
            property real lastX
            property real vel
            property double lastT
            cursorShape: Qt.ArrowCursor
            onPressed: m => { startX = m.x; lastX = m.x; lastT = Date.now(); vel = 0 }
            onPositionChanged: m => {
                if (!pressed) return
                const dx = m.x - startX
                card.dragX = dx > 0 ? dx : dx * 0.15
                const now = Date.now()
                if (now > lastT) vel = (m.x - lastX) / (now - lastT)
                lastX = m.x; lastT = now
            }
            onReleased: {
                if (card.dragX > 110 || vel > 0.9) {
                    card.dragX = 480
                    root.dismissed()
                } else if (Math.abs(card.dragX) < 4) {
                    card.dragX = 0
                    if (root.live) {
                        const n = Notifs.live[root.n.uid]
                        for (let i = 0; i < n.actions.length; i++)
                            if (n.actions[i].identifier === "default") { Notifs.invoke(root.n.uid, "default"); return }
                    }
                } else card.dragX = 0
            }
        }

        Rectangle {
            id: icon
            x: 12
            y: 12
            width: 38
            height: 38
            radius: 9
            color: root.critical ? Theme.alpha(Theme.error, 0.3) : Theme.alpha(Theme.fg, 0.12)
            clip: true
            Image {
                anchors.fill: parent
                source: root.iconSource
                sourceSize: Qt.size(76, 76)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent
                visible: root.iconSource === ""
                text: (root.n.appName || "?").charAt(0).toUpperCase()
                color: root.critical ? Theme.error : Theme.fgDim
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
        }

        Text {
            id: title
            x: 60
            y: 11
            width: parent.width - 60 - 56
            text: root.n.summary
            elide: Text.ElideRight
            maximumLineCount: 1
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            id: when
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 12
            text: root.timeText
            color: Theme.fgDim
            font.family: Theme.fontFamily
            font.pixelSize: 11
            opacity: closeBtn.opacity > 0.01 ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Pressable {
            id: closeBtn
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 8
            width: 22
            height: 22
            opacity: hover.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
            onClicked: root.dismissed()
            Rectangle {
                anchors.fill: parent
                radius: 11
                color: closeBtn.hovered ? Theme.pressFill : Theme.hoverFill
            }
            Icon { anchors.centerIn: parent; name: "ui/window-close-symbolic"; size: 10 }
        }
        Text {
            id: body
            x: 60
            y: title.y + 19
            width: parent.width - 60 - 14
            visible: text !== ""
            height: visible ? implicitHeight : 0
            text: root.n.body
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: root.inCenter ? 3 : 4
            elide: Text.ElideRight
            color: Theme.fgDim
            font.family: Theme.fontFamily
            font.pixelSize: 13
            lineHeight: 1.08
        }
        Flow {
            id: actionRow
            x: 60
            y: Math.max(body.y + body.height, title.y + 19) + 8
            width: parent.width - 60 - 14
            spacing: 6
            visible: root.actions.length > 0
            height: visible ? 28 : 0
            Repeater {
                model: root.actions
                delegate: Pressable {
                    id: act
                    required property var modelData
                    width: Math.max(64, label.implicitWidth + 24)
                    height: 28
                    pressScale: 0.96
                    onClicked: Notifs.invoke(root.n.uid, modelData.id)
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: act.pressed ? Theme.alpha(Theme.fg, 0.26) : act.hovered ? Theme.alpha(Theme.fg, 0.2) : Theme.alpha(Theme.fg, 0.13)
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: act.modelData.text
                        color: Theme.fg
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
