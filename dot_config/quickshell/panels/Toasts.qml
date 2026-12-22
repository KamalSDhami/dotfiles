import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Top-right banners, newest on top. Auto-dismiss pauses while hovered.
// While a panel is open on the right (Control Center, Notification Center, tray menu...) toasts are held
// back, timers stopped, and they slide in once it closes, so they never cover an open panel.
PanelWindow {
    id: win
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    readonly property bool hold: Ui.holdToasts
    property real presence: hold ? 0 : 1
    Behavior on presence { NumberAnimation { duration: hold ? 110 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    visible: onThisScreen && (Notifs.toasts.count > 0 || lingering) && presence > 0.01
    color: "transparent"
    anchors { top: true; right: true }
    margins { top: Theme.barHeight - 14; right: 0 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 400
    implicitHeight: Math.min(screen ? screen.height - 60 : 700, 700)
    WlrLayershell.namespace: "qs-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    // only the cards take input; the rest of this tall transparent window is click-through
    mask: Region { x: 20; y: 0; width: win.width - 20; height: Math.max(1, list.y + list.contentHeight + (more.visible ? 44 : 0) + 12) }

    property bool lingering: false
    Timer { id: linger; interval: 500; onTriggered: win.lingering = false }
    Connections { target: Notifs.toasts; function onCountChanged() { win.lingering = true; linger.restart() } }

    readonly property int maxShown: 4
    readonly property int hidden: {
        void Notifs.toasts.count
        const seen = {}
        let n = 0
        for (let i = 0; i < Notifs.toasts.count; i++) {
            const o = Notifs.toasts.get(i)
            const k = o.desktopEntry || o.appName || "unknown"
            if (!seen[k]) { seen[k] = true; n++ }
        }
        return Math.max(0, n - maxShown)
    }

    Item {
        anchors.fill: parent
        opacity: win.presence
        transform: Translate { x: Theme.reduceMotion ? 0 : 40 * (1 - win.presence) }

        ListView {
            id: list
            x: 28
            y: 20
            width: 360
            height: parent.height - 8
            interactive: false
            spacing: 0
            model: Notifs.toasts

            add: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    NumberAnimation { property: "x"; from: Theme.reduceMotion ? 0 : 48; duration: Theme.reduceMotion ? 0 : 360; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    NumberAnimation { property: "scale"; from: Theme.reduceMotion ? 1 : 0.95; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                }
            }
            remove: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; to: 0; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    NumberAnimation { property: "x"; to: 120; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                }
            }
            displaced: Transition {
                NumberAnimation { properties: "y"; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { properties: "opacity,scale"; to: 1; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }

            delegate: Item {
                id: row
                required property var model
                required property int index

                // same app: only the newest banner shows, older ones become the stack edge under it
                readonly property string appKey: model.desktopEntry || model.appName || "unknown"
                readonly property bool newestOfApp: {
                    void Notifs.toasts.count
                    for (let i = 0; i < index; i++) {
                        const o = Notifs.toasts.get(i)
                        if ((o.desktopEntry || o.appName || "unknown") === appKey) return false
                    }
                    return true
                }
                readonly property int stackSize: {
                    void Notifs.toasts.count
                    let c = 0
                    for (let i = 0; i < Notifs.toasts.count; i++) {
                        const o = Notifs.toasts.get(i)
                        if ((o.desktopEntry || o.appName || "unknown") === appKey) c++
                    }
                    return c
                }
                readonly property int slot: {
                    void Notifs.toasts.count
                    let n = 0
                    for (let i = 0; i < index; i++) {
                        const o = Notifs.toasts.get(i)
                        const k = o.desktopEntry || o.appName || "unknown"
                        let first = true
                        for (let j = 0; j < i; j++) { const q = Notifs.toasts.get(j); if ((q.desktopEntry || q.appName || "unknown") === k) { first = false; break } }
                        if (first) n++
                    }
                    return n
                }
                visible: newestOfApp && slot < win.maxShown
                width: 360
                height: visible ? card.implicitHeight + 8 + (stackSize > 2 ? 12 : stackSize > 1 ? 6 : 0) : 0

                readonly property real seconds: {
                    if (model.urgency === 2) return 0
                    const t = model.timeout
                    return t > 0 ? Math.min(t, 15) : 6
                }
                Timer {
                    interval: Math.max(500, row.seconds * 1000)
                    running: row.seconds > 0 && !card.hovered && !win.hold
                    repeat: false
                    onTriggered: Notifs.hideToast(row.model.uid)
                }
                Item {
                    visible: row.stackSize > 2
                    x: 20; y: card.implicitHeight + 5
                    width: parent.width - 40; height: 7
                    clip: true
                    Rectangle {
                        y: parent.height - height
                        width: parent.width; height: 40; radius: Theme.radiusCard
                        color: Theme.alpha(Theme.glassBase, 0.42)
                        border.width: 1; border.color: Theme.alpha(Theme.fg, 0.08)
                    }
                }
                Item {
                    visible: row.stackSize > 1
                    x: 10; y: card.implicitHeight - 1
                    width: parent.width - 20; height: 7
                    clip: true
                    Rectangle {
                        y: parent.height - height
                        width: parent.width; height: 40; radius: Theme.radiusCard
                        color: Theme.alpha(Theme.glassBase, 0.52)
                        border.width: 1; border.color: Theme.alpha(Theme.fg, 0.12)
                    }
                }
                NotificationCard {
                    id: card
                    n: row.model
                    onDismissed: Notifs.hideToast(row.model.uid)
                }
            }
        }

        Rectangle {
            id: more
            visible: win.hidden > 0
            x: list.x + (list.width - width) / 2
            y: list.y + list.contentHeight + 4
            width: moreLabel.implicitWidth + 26
            height: 28
            radius: 14
            color: Theme.glassHigh
            border.width: 1
            border.color: Theme.hairlineStrong
            Label { id: moreLabel; anchors.centerIn: parent; text: win.hidden + " more notification" + (win.hidden > 1 ? "s" : ""); font.pixelSize: 12; font.weight: Font.Medium }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.show("notifications") }
        }
    }
}
