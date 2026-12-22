pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Desktop widget layout, settings and reminders, kept in ~/.local/state/dotfiles/widgets.json.
// The file stays out of the dotfiles repo because reminders are personal.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/dotfiles"
    readonly property string file: dir + "/widgets.json"

    // ---- grid: a small widget is one cell, medium is 2x1, large is 2x2 ----
    // cells are at least minCell, then stretched so the grid ends exactly `margin` from every edge
    readonly property int minCell: 152
    readonly property int gap: 12
    readonly property int margin: 12
    readonly property var spans: ({ s: [1, 1], m: [2, 1], l: [2, 2] })
    property int cols: 8
    property int rows: 4

    readonly property var catalog: [
        { type: "clock", name: "Clock", icon: "globe-hemisphere-west", file: "ClockWidget.qml", sizes: ["s", "m"] },
        { type: "calendar", name: "Calendar", icon: "squares-four", file: "CalendarWidget.qml", sizes: ["s", "m", "l"] },
        { type: "weather", name: "Weather", icon: "sun", file: "WeatherWidget.qml", sizes: ["s", "m", "l"] },
        { type: "battery", name: "Batteries", icon: "battery-high", file: "BatteryWidget.qml", sizes: ["s", "m"] },
        { type: "system", name: "System", icon: "waveform", file: "SystemWidget.qml", sizes: ["s", "m"] },
        { type: "media", name: "Now Playing", icon: "music-notes", file: "MediaWidget.qml", sizes: ["s", "m"] },
        { type: "reminders", name: "Reminders", icon: "list-bullets", file: "RemindersWidget.qml", sizes: ["s", "m", "l"] }
    ]
    function info(type) { return catalog.find(c => c.type === type) || null }

    readonly property var defaults: [
        { type: "weather", size: "l", col: 0, row: 0 },
        { type: "calendar", size: "m", col: 2, row: 0 },
        { type: "clock", size: "m", col: 2, row: 1 },
        { type: "battery", size: "s", col: 0, row: 2 },
        { type: "system", size: "s", col: 1, row: 2 },
        { type: "media", size: "m", col: 2, row: 2 },
        { type: "reminders", size: "m", col: 4, row: 0 }
    ]

    property bool editing: false
    // open context menu: { screen, uid (0 = desktop), x, y }
    property var menu: null

    property var location: ({ name: "New Delhi", lat: 28.61, lon: 77.21 })
    property var cities: [
        { name: "London", tz: "Europe/London" },
        { name: "New York", tz: "America/New_York" },
        { name: "Tokyo", tz: "Asia/Tokyo" }
    ]
    property var reminders: []

    readonly property ListModel items: ListModel {}
    property int nextUid: 1

    function indexOf(uid) {
        for (let i = 0; i < items.count; i++) if (items.get(i).uid === uid) return i
        return -1
    }
    function get(uid) { const i = indexOf(uid); return i < 0 ? null : items.get(i) }

    function fits(col, row, size, skip) {
        const [w, h] = spans[size]
        if (col < 0 || row < 0 || col + w > cols || row + h > rows) return false
        for (let i = 0; i < items.count; i++) {
            const o = items.get(i)
            if (o.uid === skip) continue
            const [ow, oh] = spans[o.size]
            if (col < o.col + ow && o.col < col + w && row < o.row + oh && o.row < row + h) return false
        }
        return true
    }
    // nearest free position to (col, row), or null when the desktop is full
    function freeSlot(size, skip, col, row) {
        let best = null, bestD = Infinity
        for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
            if (!fits(c, r, size, skip)) continue
            const d = (c - col) * (c - col) + (r - row) * (r - row)
            if (d < bestD) { bestD = d; best = { col: c, row: r } }
        }
        return best
    }

    function add(type, size) {
        const s = freeSlot(size, 0, 0, 0)
        if (!s || !info(type)) return 0
        const uid = nextUid++
        items.append({ uid: uid, type: type, size: size, col: s.col, row: s.row })
        save()
        return uid
    }
    function remove(uid) {
        const i = indexOf(uid)
        if (i >= 0) { items.remove(i); save() }
    }
    function move(uid, col, row) {
        const i = indexOf(uid)
        if (i < 0 || !fits(col, row, items.get(i).size, uid)) return false
        items.setProperty(i, "col", col)
        items.setProperty(i, "row", row)
        save()
        return true
    }
    function resize(uid, size) {
        const i = indexOf(uid)
        if (i < 0) return false
        const o = items.get(i)
        const s = fits(o.col, o.row, size, uid) ? { col: o.col, row: o.row } : freeSlot(size, uid, o.col, o.row)
        if (!s) return false
        items.setProperty(i, "col", s.col)
        items.setProperty(i, "row", s.row)
        items.setProperty(i, "size", size)
        save()
        return true
    }

    function setLocation(l) { location = l; save() }
    function addReminder(text) {
        if (text.trim() === "") return
        reminders = reminders.concat([text.trim()])
        save()
    }
    function completeReminder(index) {
        reminders = reminders.filter((r, i) => i !== index)
        save()
    }

    function load(text) {
        let o = null
        try { o = JSON.parse(text) } catch (e) { if (text) console.warn("widgets.json: " + e) }
        if (o && o.location && isFinite(o.location.lat) && isFinite(o.location.lon)) location = o.location
        if (o && Array.isArray(o.cities)) cities = o.cities
        if (o && Array.isArray(o.reminders)) reminders = o.reminders
        items.clear()
        nextUid = 1
        for (const w of (o && Array.isArray(o.widgets) ? o.widgets : defaults)) {
            const c = info(w.type)
            if (c && c.sizes.indexOf(w.size) >= 0)
                items.append({ uid: nextUid++, type: w.type, size: w.size, col: w.col | 0, row: w.row | 0 })
        }
    }

    function save() { saver.restart() }
    function write() {
        const widgets = []
        for (let i = 0; i < items.count; i++) {
            const o = items.get(i)
            widgets.push({ type: o.type, size: o.size, col: o.col, row: o.row })
        }
        view.setText(JSON.stringify({ location: location, cities: cities, widgets: widgets, reminders: reminders }, null, 2) + "\n")
    }

    Timer { id: saver; interval: 300; onTriggered: root.write() }
    FileView {
        id: view
        path: root.file
        blockLoading: true
        printErrors: false
        onSaveFailed: error => console.warn("widgets.json not saved: " + error)
    }
    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", dir])
        load(view.text())
        if (view.text() === "") save() // so there is a file to hand-edit
    }
}
