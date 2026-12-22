import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Small: local time. Medium: local plus three cities (widgets.json "cities", IANA time zones).
Item {
    id: root
    required property var host
    readonly property bool world: host.size === "m"
    // minutes east of UTC per city; QML has no time zone database, so ask date(1)
    property var offsets: []

    SystemClock { id: clock; precision: SystemClock.Minutes; enabled: root.host.live }

    Process {
        id: zones
        command: ["sh", "-c", "for z; do TZ=\"$z\" date +%z; done", "sh"].concat(Store.cities.map(c => c.tz))
        stdout: StdioCollector {
            onStreamFinished: root.offsets = text.trim().split("\n").map(s => (s[0] === "-" ? -1 : 1) * (Number(s.substr(1, 2)) * 60 + Number(s.substr(3, 2))))
        }
    }
    // offsets only change at daylight saving switches
    Timer { interval: 30 * 60000; repeat: true; triggeredOnStart: true; running: root.world && root.host.live; onTriggered: zones.running = true }

    function there(off) { return new Date(clock.date.getTime() + (off + clock.date.getTimezoneOffset()) * 60000) }
    function diff(off) {
        const d = off + clock.date.getTimezoneOffset()
        if (d === 0) return "Same time"
        const h = Math.floor(Math.abs(d) / 60), m = Math.abs(d) % 60
        return (d > 0 ? "+" : "−") + h + (m ? ":" + String(m).padStart(2, "0") : "") + " h"
    }

    Column {
        visible: !root.world
        anchors.centerIn: parent
        spacing: 6
        Face {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(root.width, root.height) - 40
            time: clock.date
        }
        Label {
            width: root.width - 16
            horizontalAlignment: Text.AlignHCenter
            text: Store.location.name
            font.pixelSize: 11
            color: Theme.fgDim
            elide: Text.ElideRight
        }
    }

    Row {
        visible: root.world
        x: 8; anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.world ? [{ name: Store.location.name, local: true }].concat(Store.cities.slice(0, 3)) : []
            Column {
                id: city
                required property var modelData
                required property int index
                readonly property var off: modelData.local ? -clock.date.getTimezoneOffset() : root.offsets[index - 1]
                width: (root.width - 16) / 4
                spacing: 4
                Face {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 62
                    time: city.off === undefined ? clock.date : root.there(city.off)
                }
                Item { width: 1; height: 4 }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: city.modelData.name; elide: Text.ElideRight; font.pixelSize: 11; font.weight: Font.DemiBold }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: city.modelData.local ? "Local" : city.off === undefined ? "" : root.diff(city.off)
                    font.pixelSize: 10
                    color: Theme.fgDim
                }
            }
        }
    }
}
