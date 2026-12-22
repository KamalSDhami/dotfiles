import QtQuick
import QtQuick.Effects
import Quickshell
import "../common"
import "../services"

// One notification, macOS style: app icon, bold title, relative time, clamped body, actions.
// Swipe right (or click the x) to dismiss; click the card for its default action.
Item {
    id: root
    required property var n
    property bool inCenter: false
    property int cardWidth: 360
    property int bodyLines: inCenter ? 3 : 2
    readonly property alias hovered: hover.hovered
    signal dismissed()
    signal activated()

    width: cardWidth
    property real heightFactor: 1
    implicitHeight: card.height * heightFactor
    clip: heightFactor < 1

    // dismiss with a tail: slide out, then collapse so the neighbours close the gap, then tell the owner
    property bool leaving: false
    property real flick: 0
    function dismissCard() {
        if (leaving) return
        leaving = true
        exitAnim.start()
    }
    SequentialAnimation {
        id: exitAnim
        NumberAnimation { target: card; property: "dragX"; to: root.width * 1.15; duration: Math.max(120, Math.min(260, (root.width * 1.15 - card.dragX) / Math.max(root.flick, 0.6))); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        NumberAnimation { target: root; property: "heightFactor"; to: 0; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        ScriptAction { script: root.dismissed() }
    }

    readonly property bool live: n ? Notifs.isLive(n.uid) : false
    readonly property var actions: live && n.actionsJson ? JSON.parse(n.actionsJson) : []
    readonly property bool critical: n.urgency === 2

    function ago(t) {
        const s = Math.floor((Date.now() - t) / 1000)
        if (s < 45) return "now"
        if (s < 3600) return Math.max(1, Math.round(s / 60)) + "m"
        if (s < 86400) return Qt.formatDateTime(new Date(t), "h:mm AP")
        return Qt.formatDateTime(new Date(t), "d MMM")
    }
    property string timeText: ago(n.time)
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.timeText = root.ago(root.n.time) }

    // Quickshell turns an icon NAME sent as the notification image into image://icon/<name>; treat that as an icon
    readonly property bool imageIsIcon: !!n.image && String(n.image).indexOf("image://icon/") === 0
    readonly property string iconName: imageIsIcon ? decodeURIComponent(String(n.image).substring(13)) : (n.appIcon || "")
    readonly property string appIconSource: {
        const ic = iconName
        if (ic && (ic.charAt(0) === "/" || ic.indexOf("file:") === 0)) return ic
        if (ic) { const p = Quickshell.iconPath(ic, true); if (p) return p }
        const e = n.desktopEntry ? DesktopEntries.heuristicLookup(n.desktopEntry) : (n.appName ? DesktopEntries.heuristicLookup(n.appName) : null)
        if (e && e.icon) { const p = Quickshell.iconPath(e.icon, true); if (p) return p }
        return ""
    }
    readonly property bool hasPicture: !!n.image && !imageIsIcon
    readonly property bool symbolic: !hasPicture && String(appIconSource).indexOf("-symbolic") >= 0
    readonly property string iconSource: hasPicture ? n.image : appIconSource

    HoverHandler { id: hover }

    Item {
        id: card
        width: parent.width
        height: Math.max(66, body.y + body.height + (actionRow.visible ? actionRow.height + 8 : 0) + 14)
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

        // swipe to dismiss: tracks the pointer 1:1, flicks away past a threshold or velocity
        property real dragX: 0
        x: dragX
        opacity: 1 - Math.min(1, Math.max(0, dragX) / 320)
        scale: swipe.pressed && Math.abs(dragX) < 4 ? 0.985 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on dragX { enabled: !swipe.pressed && !root.leaving && !Theme.reduceMotion; SpringAnimation { spring: 4; damping: 0.6; epsilon: 0.5 } }

        Glass {
            anchors.fill: parent
            radius: Theme.radiusCard
            fill: Theme.glassHigh
            elevation: 1
        }

        MouseArea {
            id: swipe
            anchors.fill: parent
            property real startX
            property real lastX
            property real vel
            property double lastT
            property var samples: []
            cursorShape: Qt.ArrowCursor
            onPressed: m => { startX = m.x; lastX = m.x; lastT = Date.now(); vel = 0; samples = [] }
            onPositionChanged: m => {
                if (!pressed) return
                const dx = m.x - startX
                card.dragX = dx > 0 ? dx : dx * 0.15
                const now = Date.now()
                if (now > lastT) {
                    samples.push((m.x - lastX) / (now - lastT))
                    if (samples.length > 3) samples.shift()
                    vel = samples.reduce((a, b) => a + b, 0) / samples.length
                }
                lastX = m.x; lastT = now
            }
            onReleased: {
                if (card.dragX > 110 || (card.dragX > 24 && vel > 0.3)) { root.flick = vel; root.dismissCard() } else if (Math.abs(card.dragX) < 4) {
                    card.dragX = 0
                    root.activated()
                    if (root.live) {
                        const n = Notifs.live[root.n.uid]
                        for (let i = 0; i < n.actions.length; i++)
                            if (n.actions[i].identifier === "default") { Notifs.invoke(root.n.uid, "default"); return }
                    }
                } else card.dragX = 0
            }
        }

        // app icon (or the notification's own picture, masked to a rounded square)
        Item {
            id: icon
            x: 14
            y: 14
            width: 38
            height: 38
            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusControl
                visible: pic.status !== Image.Ready
                color: root.critical ? Theme.alpha(Theme.error, 0.3) : Theme.alpha(Theme.fg, 0.14)
                Icon {
                    anchors.centerIn: parent
                    name: "bell"
                    size: 20
                    filled: true
                    color: root.critical ? Theme.error : Theme.fgDim
                }
            }
            Image {
                id: pic
                anchors.fill: parent
                source: root.iconSource
                sourceSize: Qt.size(76, 76)
                fillMode: root.hasPicture ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                smooth: true
                mipmap: true
                asynchronous: true
                visible: false
            }
            Rectangle { id: mask; anchors.fill: parent; radius: 10; visible: false; layer.enabled: true }
            MultiEffect {
                anchors.fill: parent
                source: pic
                visible: pic.status === Image.Ready
                maskEnabled: root.hasPicture
                maskSource: mask
                colorization: root.symbolic ? 1 : 0
                colorizationColor: Theme.fg
            }
            // small app badge when the big picture is the notification's own image
            Image {
                visible: root.hasPicture && root.appIconSource !== ""
                x: parent.width - 14
                y: parent.height - 14
                width: 18; height: 18
                source: root.appIconSource
                sourceSize: Qt.size(36, 36)
                smooth: true
            }
        }

        Label {
            id: title
            x: 62
            y: 12
            width: parent.width - 62 - 62
            height: 18
            text: root.n.summary || root.n.appName
            elide: Text.ElideRight
            maximumLineCount: 1
            font.weight: Font.DemiBold
            font.pixelSize: 13
        }
        Label {
            id: when
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 12
            height: 18
            text: root.timeText
            color: Theme.fgDim
            font.pixelSize: 12
            opacity: closeBtn.opacity > 0.01 ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Pressable {
            id: closeBtn
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 10
            width: 22
            height: 22
            pressScale: 0.88
            opacity: hover.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
            onClicked: root.dismissCard()
            Rectangle {
                anchors.fill: parent
                radius: 11
                color: closeBtn.pressed ? Theme.alpha(Theme.fg, 0.3) : closeBtn.hovered ? Theme.alpha(Theme.fg, 0.22) : Theme.alpha(Theme.fg, 0.14)
            }
            Icon { anchors.centerIn: parent; name: "x"; size: 11; bold: true }
        }
        Label {
            id: body
            x: 62
            y: title.y + 19
            width: parent.width - 62 - 16
            visible: text !== ""
            height: visible ? implicitHeight : 0
            text: root.n.body
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: root.bodyLines
            elide: Text.ElideRight
            color: Theme.alpha(Theme.fg, 0.82)
            font.pixelSize: 13
            lineHeight: 1.1
            verticalAlignment: Text.AlignTop
        }
        Flow {
            id: actionRow
            x: 62
            y: Math.max(body.y + body.height, title.y + 19) + 8
            width: parent.width - 62 - 16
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
                    pressScale: 0.95
                    onClicked: Notifs.invoke(root.n.uid, modelData.id)
                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: act.pressed ? Theme.alpha(Theme.fg, 0.28) : act.hovered ? Theme.alpha(Theme.fg, 0.22) : Theme.alpha(Theme.fg, 0.15)
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    Label {
                        id: label
                        anchors.centerIn: parent
                        text: act.modelData.text
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
