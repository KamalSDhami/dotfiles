import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

// Display arrangement, mode, scale and night light settings.
Page {
    id: page

    property var list: []
    property string selected: ""
    readonly property var currentMon: list.find(m => m.name === selected) || null

    readonly property var timeOptions: {
        const out = []
        for (let h = 0; h < 24; h++) {
            for (const m of [0, 30]) {
                const hh = (h < 10 ? "0" : "") + h
                const mm = m === 0 ? "00" : "30"
                const h12 = h % 12 === 0 ? 12 : h % 12
                const ampm = h < 12 ? "AM" : "PM"
                out.push({ id: hh + ":" + mm, label: h12 + ":" + mm + " " + ampm })
            }
        }
        return out
    }

    function displayName(name) {
        return name === "eDP-1" ? "Built-in Display" : name
    }

    function refresh() {
        if (!monProc.running) monProc.running = true
    }

    function parseMode(s) {
        const at = s.indexOf("@")
        if (at < 0) return null
        const res = s.slice(0, at)
        const rateStr = s.slice(at + 1).replace(/Hz$/i, "")
        return { res: res, rateStr: rateStr, rateNum: parseFloat(rateStr) }
    }

    function resolutionOptions(mon) {
        if (!mon || !mon.availableModes) return []
        const seen = {}
        const out = []
        for (const m of mon.availableModes) {
            const p = parseMode(m)
            if (p && !seen[p.res]) {
                seen[p.res] = true
                out.push({ id: p.res, label: p.res })
            }
        }
        return out
    }

    function rateOptions(mon, res) {
        if (!mon || !mon.availableModes) return []
        const seen = {}
        const out = []
        for (const m of mon.availableModes) {
            const p = parseMode(m)
            if (p && p.res === res && !seen[p.rateStr]) {
                seen[p.rateStr] = true
                out.push({ id: p.rateStr, label: Math.round(p.rateNum) + " Hz" })
            }
        }
        return out
    }

    function currentRateId(mon) {
        if (!mon) return ""
        const opts = rateOptions(mon, mon.width + "x" + mon.height)
        if (opts.length === 0) return ""
        let best = opts[0].id
        let bestDiff = Infinity
        for (const o of opts) {
            const d = Math.abs(parseFloat(o.id) - mon.refreshRate)
            if (d < bestDiff) { bestDiff = d; best = o.id }
        }
        return best
    }

    function bestRateForRes(mon, res) {
        const opts = rateOptions(mon, res)
        if (opts.length === 0) return "60.00"
        const match = opts.find(o => Math.abs(parseFloat(o.id) - mon.refreshRate) < 0.05)
        return match ? match.id : opts[0].id
    }

    function scaleOptions(mon) {
        if (!mon) return []
        const out = []
        for (let k = 60; k <= 360; k++) {
            if ((mon.width * 120) % k === 0 && (mon.height * 120) % k === 0 && (mon.width * 120) / k >= 640) {
                const s = k / 120
                out.push({ id: Number(s.toFixed(6)), label: Math.round(s * 100) + "%" })
            }
        }
        return out
    }

    function currentScaleId(mon) {
        if (!mon) return 1
        const s = mon.scale || 1
        const opts = scaleOptions(mon)
        const match = opts.find(o => Math.abs(o.id - s) < 0.005)
        return match ? match.id : s
    }

    function currentPositionSide(mon) {
        if (!mon || page.list.length < 2) return ""
        const other = page.list.find(m => m.name !== mon.name)
        if (!other) return ""
        const mw = Math.round(mon.width / (mon.scale || 1))
        const mh = Math.round(mon.height / (mon.scale || 1))
        const ow = Math.round(other.width / (other.scale || 1))
        const oh = Math.round(other.height / (other.scale || 1))
        if (mon.x + mw <= other.x) return "left"
        if (mon.x >= other.x + ow) return "right"
        if (mon.y + mh <= other.y) return "above"
        if (mon.y >= other.y + oh) return "below"
        return ""
    }

    function applyPosition(mon, side) {
        if (!mon || page.list.length < 2) return
        const other = page.list.find(m => m.name !== mon.name)
        if (!other) return
        const mw = Math.round(mon.width / (mon.scale || 1))
        const mh = Math.round(mon.height / (mon.scale || 1))
        const ow = Math.round(other.width / (other.scale || 1))
        const oh = Math.round(other.height / (other.scale || 1))
        let nx = other.x
        let ny = other.y
        if (side === "left") nx = other.x - mw
        else if (side === "right") nx = other.x + ow
        else if (side === "above") ny = other.y - mh
        else if (side === "below") ny = other.y + oh
        const pos = nx + "x" + ny
        if (pos === mon.x + "x" + mon.y) return
        const mode = mon.width + "x" + mon.height + "@" + currentRateId(mon)
        tryMonitor(mon.name, mode, String(mon.scale || 1), pos)
    }

    function tryMonitor(name, mode, scale, position) {
        Store.push(["monitor-try", name, mode, String(scale), position, "15"])
        Popups.open(confirmSheet)
    }

    Component.onCompleted: refresh()

    Connections {
        target: Store
        function onBusyChanged() {
            if (!Store.busy) page.refresh()
        }
    }

    Process {
        id: monProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text)
                    if (Array.isArray(parsed)) {
                        page.list = parsed
                        if (parsed.length > 0 && !parsed.some(m => m.name === page.selected))
                            page.selected = parsed[0].name
                    }
                } catch (e) {}
            }
        }
    }

    Component {
        id: confirmSheet
        Sheet {
            id: sheet
            property int seconds: 15
            title: "Keep these display settings?"
            message: "Reverting in " + seconds + " seconds"
            Timer {
                interval: 1000
                repeat: true
                running: true
                onTriggered: {
                    if (sheet.seconds <= 1) {
                        stop()
                        Popups.close()
                        page.refresh()
                    } else {
                        sheet.seconds -= 1
                    }
                }
            }
            buttons: [
                Btn {
                    text: "Revert"
                    onClicked: {
                        Store.push(["monitor-revert"])
                        Popups.close()
                    }
                },
                Btn {
                    text: "Keep"
                    primary: true
                    onClicked: {
                        Store.push(["monitor-keep"])
                        Popups.close()
                    }
                }
            ]
        }
    }

    Rectangle {
        id: preview
        width: parent.width
        height: 150
        radius: 14
        color: Theme.alpha(Theme.fg, 0.065)
        border.width: 1
        border.color: Theme.alpha(Theme.fg, 0.08)
        clip: true

        readonly property var bounds: {
            if (!page.list || page.list.length === 0) return { minX: 0, minY: 0, factor: 1, ox: 0, oy: 0 }
            let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity
            for (const m of page.list) {
                const s = m.scale || 1
                const w = m.width / s
                const h = m.height / s
                if (m.x < minX) minX = m.x
                if (m.y < minY) minY = m.y
                if (m.x + w > maxX) maxX = m.x + w
                if (m.y + h > maxY) maxY = m.y + h
            }
            const totalW = Math.max(1, maxX - minX)
            const totalH = Math.max(1, maxY - minY)
            const pad = 18
            const availW = Math.max(1, width - pad * 2)
            const availH = Math.max(1, height - pad * 2)
            const factor = Math.min(availW / totalW, availH / totalH)
            return {
                minX: minX,
                minY: minY,
                factor: factor,
                ox: (width - totalW * factor) / 2,
                oy: (height - totalH * factor) / 2
            }
        }

        Repeater {
            model: page.list
            delegate: Rectangle {
                required property var modelData
                readonly property real sc: modelData.scale || 1
                readonly property bool isSelected: modelData.name === page.selected
                x: preview.bounds.ox + (modelData.x - preview.bounds.minX) * preview.bounds.factor
                y: preview.bounds.oy + (modelData.y - preview.bounds.minY) * preview.bounds.factor
                width: (modelData.width / sc) * preview.bounds.factor
                height: (modelData.height / sc) * preview.bounds.factor
                radius: 8
                color: isSelected ? Theme.alpha(Theme.accent, 0.22) : Theme.alpha(Theme.fg, 0.10)
                border.width: isSelected ? 2 : 1
                border.color: isSelected ? Theme.accent : Theme.alpha(Theme.fg, 0.22)

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 10
                    spacing: 2
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        text: page.displayName(modelData.name)
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        font.pixelSize: 10
                        color: Theme.fgDim
                        text: modelData.width + "×" + modelData.height
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.selected = modelData.name
                }
            }
        }
    }

    Group {
        visible: page.currentMon !== null
        title: page.currentMon ? page.displayName(page.currentMon.name) : ""

        SettingRow {
            label: "Resolution"
            Select {
                options: page.resolutionOptions(page.currentMon)
                current: page.currentMon ? (page.currentMon.width + "x" + page.currentMon.height) : ""
                onPicked: id => {
                    const m = page.currentMon
                    if (!m || id === (m.width + "x" + m.height)) return
                    const mode = id + "@" + page.bestRateForRes(m, id)
                    page.tryMonitor(m.name, mode, String(m.scale || 1), m.x + "x" + m.y)
                }
            }
        }

        SettingRow {
            label: "Refresh rate"
            Select {
                options: page.currentMon ? page.rateOptions(page.currentMon, page.currentMon.width + "x" + page.currentMon.height) : []
                current: page.currentRateId(page.currentMon)
                onPicked: id => {
                    const m = page.currentMon
                    if (!m || id === page.currentRateId(m)) return
                    const mode = m.width + "x" + m.height + "@" + id
                    page.tryMonitor(m.name, mode, String(m.scale || 1), m.x + "x" + m.y)
                }
            }
        }

        SettingRow {
            label: "Scale"
            detail: "Only scales that give whole pixels on this panel"
            Select {
                options: page.scaleOptions(page.currentMon)
                current: page.currentScaleId(page.currentMon)
                onPicked: id => {
                    const m = page.currentMon
                    if (!m || Math.abs(id - (m.scale || 1)) < 0.005) return
                    const mode = m.width + "x" + m.height + "@" + page.currentRateId(m)
                    page.tryMonitor(m.name, mode, String(id), m.x + "x" + m.y)
                }
            }
        }

        SettingRow {
            visible: page.list.length >= 2
            label: "Position"
            Segmented {
                segment: 64
                options: [
                    { id: "left", label: "Left" },
                    { id: "right", label: "Right" },
                    { id: "above", label: "Above" },
                    { id: "below", label: "Below" }
                ]
                current: page.currentPositionSide(page.currentMon)
                onPicked: id => page.applyPosition(page.currentMon, id)
            }
        }

        SettingRow {
            visible: page.currentMon !== null && Store.monitors && Store.monitors[page.currentMon.name] !== undefined
            label: "Display settings"
            Btn {
                text: "Use automatic settings"
                onClicked: Store.push(["monitor", page.currentMon.name, "reset"])
            }
        }
    }

    Group {
        title: "Night Light"
        KeyToggle {
            visible: !Store.get("nightlight.schedule", false)
            key: "nightlight.enabled"
            label: "Night light"
        }
        KeySlider {
            key: "nightlight.temperature"
            from: 2500
            to: 6000
            step: 100
            label: "Color temperature"
            detail: "Lower is warmer"
            format: v => v + " K"
        }
        KeyToggle {
            key: "nightlight.schedule"
            label: "Turn on at set times"
        }
        KeySelect {
            visible: Store.get("nightlight.schedule", false)
            key: "nightlight.from"
            label: "From"
            options: page.timeOptions
        }
        KeySelect {
            visible: Store.get("nightlight.schedule", false)
            key: "nightlight.to"
            label: "To"
            options: page.timeOptions
        }
    }

    ResetRow { sections: ["nightlight"] }
}
