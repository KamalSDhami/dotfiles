pragma Singleton
import QtQuick
import Quickshell
import "../common"
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification daemon (org.freedesktop.Notifications) plus history and Do Not Disturb.
Singleton {
    id: root

    property bool dnd: false
    property int unread: 0
    property double lastSeen: 0
    property alias history: historyModel
    property alias toasts: toastModel
    readonly property int count: historyModel.count
    property var live: ({})
    property var byServerId: ({})

    ListModel { id: historyModel; dynamicRoles: true }
    ListModel { id: toastModel; dynamicRoles: true }

    function isLive(uid) { return live[uid] !== undefined }

    // ---- grouping by app, newest group first (Notification Center) ----
    property var groups: []
    property var expanded: ({})
    function groupKey(e) { return e.desktopEntry || e.appName || "unknown" }
    function regroup() {
        const byKey = {}
        const order = []
        for (let i = 0; i < historyModel.count; i++) {
            const e = historyModel.get(i)
            const k = groupKey(e)
            if (!byKey[k]) { byKey[k] = { key: k, app: e.appName || k, icon: e.appIcon, desktopEntry: e.desktopEntry, items: [] }; order.push(k) }
            byKey[k].items.push(JSON.parse(JSON.stringify(e)))
        }
        groups = order.map(k => byKey[k])
    }
    function toggleExpanded(key) {
        const o = Object.assign({}, expanded)
        o[key] = !o[key]
        expanded = o
    }
    function clearGroup(key) {
        const uids = []
        for (let i = 0; i < historyModel.count; i++) if (groupKey(historyModel.get(i)) === key) uids.push(historyModel.get(i).uid)
        for (const u of uids) { hideToast(u); forget(u, false) }
    }
    Connections {
        target: historyModel
        function onCountChanged() { regroupSoon.restart() }
        function onDataChanged() { regroupSoon.restart() }
    }
    Timer { id: regroupSoon; interval: 16; onTriggered: root.regroup() }

    function snapshot(n, uid, time) {
        const acts = []
        for (let i = 0; i < n.actions.length; i++) {
            const a = n.actions[i]
            if (a.identifier !== "default") acts.push({ id: a.identifier, text: a.text })
        }
        return {
            uid: uid,
            appName: n.appName || "",
            appIcon: n.appIcon || "",
            image: n.image || "",
            desktopEntry: n.desktopEntry || "",
            summary: n.summary || "",
            body: n.body || "",
            urgency: n.urgency,
            time: time,
            timeout: n.expireTimeout,
            actionsJson: JSON.stringify(acts)
        }
    }

    function indexOf(model, uid) {
        for (let i = 0; i < model.count; i++) if (model.get(i).uid === uid) return i
        return -1
    }

    function add(n) {
        n.tracked = true
        const existing = byServerId[n.id]
        if (existing !== undefined && live[existing] === n) {
            refresh(n, existing)
            return
        }
        const uid = Date.now() + "-" + n.id
        live[uid] = n
        byServerId[n.id] = uid
        const entry = snapshot(n, uid, Date.now())
        historyModel.insert(0, entry)
        if (!dnd || n.urgency === NotificationUrgency.Critical) toastModel.insert(0, entry)
        recount()
        saveSoon.restart()

        n.summaryChanged.connect(() => refresh(n, uid))
        n.bodyChanged.connect(() => refresh(n, uid))
        n.appIconChanged.connect(() => refresh(n, uid))
        n.imageChanged.connect(() => refresh(n, uid))
        n.actionsChanged.connect(() => refresh(n, uid))
        n.closed.connect(reason => forget(uid, true))
    }

    function refresh(n, uid) {
        const snap = snapshot(n, uid, 0)
        for (const model of [historyModel, toastModel]) {
            const i = indexOf(model, uid)
            if (i < 0) continue
            for (const k of ["appIcon", "image", "summary", "body", "actionsJson"]) model.setProperty(i, k, snap[k])
        }
        saveSoon.restart()
    }

    function forget(uid, fromServer) {
        const n = live[uid]
        delete live[uid]
        for (const model of [historyModel, toastModel]) {
            const i = indexOf(model, uid)
            if (i >= 0) model.remove(i)
        }
        if (n && !fromServer) { try { n.dismiss() } catch (e) {} }
        recount()
        saveSoon.restart()
    }

    function hideToast(uid) {
        const i = indexOf(toastModel, uid)
        if (i >= 0) toastModel.remove(i)
    }

    function invoke(uid, actionId) {
        const n = live[uid]
        if (n) {
            for (let i = 0; i < n.actions.length; i++)
                if (n.actions[i].identifier === actionId) { n.actions[i].invoke(); break }
        }
        forget(uid, false)
    }

    function clearAll() {
        const uids = []
        for (let i = 0; i < historyModel.count; i++) uids.push(historyModel.get(i).uid)
        toastModel.clear()
        for (const u of uids) forget(u, false)
    }

    function markSeen() { lastSeen = Date.now(); recount() }

    function recount() {
        let c = 0
        for (let i = 0; i < historyModel.count; i++) if (historyModel.get(i).time > lastSeen) c++
        unread = c
    }

    function toggleDnd() {
        dnd = !dnd
        if (dnd) {
            for (let i = toastModel.count - 1; i >= 0; i--)
                if (toastModel.get(i).urgency !== NotificationUrgency.Critical) toastModel.remove(i)
        }
        saveSoon.restart()
    }

    NotificationServer {
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: false
        imageSupported: true
        persistenceSupported: true
        onNotification: n => root.add(n)
    }

    // ---- persistence: history + DND survive a shell restart (actions do not) ----
    readonly property string storePath: Theme.home + "/.local/state/dotfiles/notifications.json"

    Timer { id: saveSoon; interval: 600; onTriggered: root.save() }

    function save() {
        const items = []
        for (let i = 0; i < Math.min(historyModel.count, 100); i++) {
            const e = historyModel.get(i)
            items.push({ uid: e.uid, appName: e.appName, appIcon: e.appIcon, image: e.image.indexOf("image://") === 0 ? "" : e.image,
                         desktopEntry: e.desktopEntry, summary: e.summary, body: e.body, urgency: e.urgency, time: e.time })
        }
        store.setText(JSON.stringify({ dnd: dnd, lastSeen: lastSeen, items: items }))
    }

    FileView {
        id: store
        path: root.storePath
        printErrors: false
        onLoaded: {
            try {
                const o = JSON.parse(text())
                root.dnd = !!o.dnd
                root.lastSeen = o.lastSeen || 0
                for (const e of (o.items || [])) {
                    e.actionsJson = "[]"
                    e.timeout = 0
                    historyModel.append(e)
                }
                root.recount()
            } catch (err) { console.warn("notifications.json: " + err) }
        }
    }
}
