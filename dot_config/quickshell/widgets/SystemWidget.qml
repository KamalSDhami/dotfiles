import QtQuick
import "../common"

// CPU, memory and disk. Sampled every 3 s, only while the widget can be seen.
Item {
    id: root
    required property var host
    readonly property var meters: [
        { name: "CPU", value: SysStats.cpu, detail: SysStats.temp ? SysStats.temp + "°C" : "" },
        { name: "Memory", value: SysStats.mem, detail: gb(SysStats.memUsed) + " / " + gb(SysStats.memTotal) + " GB" },
        { name: "Disk", value: SysStats.disk, detail: gb(SysStats.diskTotal - SysStats.diskUsed) + " GB free" }
    ]
    function gb(b) { return (b / 1073741824).toFixed(b < 10737418240 ? 1 : 0) }

    Timer { interval: 3000; repeat: true; triggeredOnStart: true; running: root.host.live; onTriggered: SysStats.sample() }

    Column {
        visible: root.host.size === "s"
        x: 16; anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 32
        spacing: 18
        Repeater {
            model: 3
            Item {
                id: bar
                required property int index
                readonly property var m: root.meters[index]
                width: parent.width
                height: 27
                Label { height: 16; text: bar.m.name; font.pixelSize: 12; font.weight: Font.DemiBold }
                Label { x: parent.width - width; height: 16; text: Math.round(bar.m.value * 100) + "%"; font.pixelSize: 12; color: Theme.fgDim; font.features: ({ "tnum": 1 }) }
                Rectangle {
                    y: 21
                    width: parent.width; height: 6; radius: 3
                    color: Theme.alpha(Theme.fg, 0.14)
                    Rectangle { width: Math.max(6, parent.width * bar.m.value); height: 6; radius: 3; color: bar.m.value > 0.9 ? Theme.destructive : Theme.accent }
                }
            }
        }
    }

    Row {
        visible: root.host.size === "m"
        x: 10; anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: 3
            Column {
                id: gauge
                required property int index
                readonly property var m: root.meters[index]
                width: (root.width - 20) / 3
                spacing: 6
                Ring {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 72; height: 72
                    stroke: 6
                    value: gauge.m.value
                    color: gauge.m.value > 0.9 ? Theme.destructive : Theme.accent
                    Label { anchors.centerIn: parent; text: Math.round(gauge.m.value * 100) + "%"; font.pixelSize: 16; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 }) }
                }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: gauge.m.name; font.pixelSize: 12; font.weight: Font.DemiBold }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: gauge.m.detail; font.pixelSize: 10; color: Theme.fgDim }
            }
        }
    }
}
