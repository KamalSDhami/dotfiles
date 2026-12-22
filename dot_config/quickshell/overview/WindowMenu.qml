import QtQuick
import Quickshell
import "../common"
import "../services"

// Right-click menu of a window in Mission Control.
Item {
    id: root
    property var entry: null
    property real atX: 0
    property real atY: 0
    property var desktopIds: []
    property string monitorName: ""
    signal dismissed()

    visible: entry !== null

    readonly property string appName: {
        if (!entry) return ""
        const e = DesktopEntries.heuristicLookup(entry.cls)
        return e && e.name ? e.name : entry.cls
    }
    readonly property var rows: {
        if (!entry) return []
        const out = []
        for (const id of desktopIds)
            if (id !== entry.desk) out.push({ text: "Move to Desktop " + id, run: () => Mc.moveWindow(entry.addr, id) })
        if (desktopIds.length < 10) out.push({ text: "Move to New Desktop", run: () => Mc.moveToNew(entry.addr, monitorName) })
        if (entry.cls) {
            const here = Mc.assigned[entry.cls] === entry.desk
            out.push({ line: true })
            out.push({ text: "Always Open " + appName + " on Desktop " + entry.desk, checked: here,
                       run: () => Mc.assign(entry.cls, here ? 0 : entry.desk) })
            if (!here && Mc.assigned[entry.cls])
                out.push({ text: "Stop Opening It on Desktop " + Mc.assigned[entry.cls], run: () => Mc.assign(entry.cls, 0) })
        }
        out.push({ line: true })
        out.push({ text: "Close Window", run: () => Mc.closeWindow(entry.addr) })
        return out
    }

    FontMetrics { id: metrics; font.family: Theme.fontFamily; font.pixelSize: 13 }
    // widest row: check column (26) + text + right padding
    readonly property real rowW: rows.reduce((w, r) => Math.max(w, Math.ceil(metrics.advanceWidth(r.text || "")) + 40), 208)

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.dismissed()
    }
    Glass {
        width: root.rowW + 12
        height: col.implicitHeight + 12
        x: Math.max(8, Math.min(root.atX, root.width - width - 8))
        y: Math.max(8, Math.min(root.atY, root.height - height - 8))
        radius: Theme.radiusMenu
        elevation: 1
        fill: Theme.alpha(Theme.glassBase, Theme.solidSurfaces ? 0.98 : 0.82)

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        Column {
            id: col
            x: 6
            y: 6
            Repeater {
                model: root.rows
                delegate: Item {
                    id: row
                    required property var modelData
                    readonly property bool line: !!modelData.line
                    width: root.rowW
                    height: line ? 9 : 26
                    Rectangle {
                        visible: row.line
                        anchors.verticalCenter: parent.verticalCenter
                        x: 8
                        width: parent.width - 16
                        height: 1
                        color: Theme.hairlineStrong
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusMenuRow
                        color: Theme.accent
                        visible: !row.line && hit.containsMouse
                    }
                    Icon {
                        x: 7
                        anchors.verticalCenter: parent.verticalCenter
                        name: "check"
                        bold: true
                        size: 12
                        visible: !!row.modelData.checked
                    }
                    Label {
                        id: label
                        x: 26
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.text || ""
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        enabled: !row.line
                        hoverEnabled: true
                        onClicked: { row.modelData.run(); root.dismissed() }
                    }
                }
            }
        }
    }
}
