import QtQuick
import "../common"

// Current weather, next hours and next days for the city in widgets.json.
Item {
    id: root
    required property var host
    readonly property bool small: host.size === "s"
    readonly property var d: Weather.current ? Weather.data : null
    readonly property var now: d ? Weather.kind(d.current.weather_code, d.current.is_day) : null

    Timer { interval: 5 * 60000; repeat: true; triggeredOnStart: true; running: root.host.live; onTriggered: Weather.refresh() }

    function deg(v) { return Math.round(v) + "°" }
    function hour(s) { const h = Number(s.substr(11, 2)); return (h % 12 || 12) + (h < 12 ? "AM" : "PM") }

    Label {
        visible: !root.d
        anchors.centerIn: parent
        text: Weather.failed ? "Weather unavailable" : "Loading weather…"
        color: Theme.fgDim
        font.pixelSize: 12
    }

    Item {
        anchors.fill: parent
        anchors.margins: 16
        visible: !!root.d

        Label { width: parent.width - (root.small ? 0 : 130); height: 18; text: Store.location.name; elide: Text.ElideRight; font.weight: Font.DemiBold }
        Label { y: 18; text: root.d ? root.deg(root.d.current.temperature_2m) : ""; font.pixelSize: 38; font.weight: Font.Light; renderType: Text.QtRendering }

        Column {
            x: root.small ? 0 : parent.width - width
            y: root.small ? parent.height - height : 0
            width: root.small ? parent.width : 130
            spacing: 2
            Glyph { x: root.small ? 0 : parent.width - width; name: root.now ? root.now.icon : ""; size: 18 }
            Label { width: parent.width; horizontalAlignment: root.small ? Text.AlignLeft : Text.AlignRight; text: root.now ? root.now.label : ""; font.pixelSize: 12; font.weight: Font.Medium }
            Label {
                width: parent.width
                horizontalAlignment: root.small ? Text.AlignLeft : Text.AlignRight
                text: root.d ? "H:" + root.deg(root.d.daily.temperature_2m_max[0]) + "  L:" + root.deg(root.d.daily.temperature_2m_min[0]) : ""
                font.pixelSize: 12
                color: Theme.fgDim
            }
        }

        Row {
            visible: !root.small
            y: root.host.size === "m" ? parent.height - height : 74
            Repeater {
                model: root.d && !root.small ? root.d.hourly.time.slice(0, 6) : []
                Column {
                    id: h
                    required property string modelData
                    required property int index
                    width: (root.width - 32) / 6
                    spacing: 4
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: h.index === 0 ? "Now" : root.hour(h.modelData); font.pixelSize: 10; font.weight: Font.DemiBold; color: Theme.fgDim }
                    Glyph { anchors.horizontalCenter: parent.horizontalCenter; size: 16; name: Weather.kind(root.d.hourly.weather_code[h.index], root.d.hourly.is_day[h.index]).icon }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.deg(root.d.hourly.temperature_2m[h.index]); font.pixelSize: 12; font.weight: Font.Medium }
                }
            }
        }

        Rectangle { visible: root.host.size === "l"; y: 134; width: parent.width; height: 1; color: Theme.hairline }

        Column {
            visible: root.host.size === "l"
            y: 141
            width: parent.width
            Repeater {
                model: root.d && root.host.size === "l" ? root.d.daily.time.slice(1, 6) : []
                Item {
                    id: day
                    required property string modelData
                    required property int index
                    readonly property real lo: root.d.daily.temperature_2m_min[index + 1]
                    readonly property real hi: root.d.daily.temperature_2m_max[index + 1]
                    readonly property real floor: Math.min(...root.d.daily.temperature_2m_min.slice(1, 6))
                    readonly property real ceil: Math.max(...root.d.daily.temperature_2m_max.slice(1, 6))
                    width: parent.width
                    height: Math.floor((root.height - 32 - 141) / 5)
                    Label { height: parent.height; text: Qt.formatDate(new Date(day.modelData + "T12:00"), "ddd"); font.weight: Font.Medium }
                    Glyph { x: 52; anchors.verticalCenter: parent.verticalCenter; size: 16; name: Weather.kind(root.d.daily.weather_code[day.index + 1], true).icon }
                    Label { x: 84; width: 30; height: parent.height; horizontalAlignment: Text.AlignRight; text: root.deg(day.lo); color: Theme.fgDim }
                    Rectangle {
                        id: track
                        x: 124; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 124 - 38; height: 4; radius: 2
                        color: Theme.alpha(Theme.fg, 0.14)
                        Rectangle {
                            x: track.width * (day.lo - day.floor) / Math.max(1, day.ceil - day.floor)
                            width: Math.max(4, track.width * (day.hi - day.lo) / Math.max(1, day.ceil - day.floor))
                            height: parent.height; radius: 2
                            color: Theme.alpha(Theme.fg, 0.85)
                        }
                    }
                    Label { x: parent.width - width; width: 30; height: parent.height; horizontalAlignment: Text.AlignRight; text: root.deg(day.hi) }
                }
            }
        }
    }
}
