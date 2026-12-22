pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, memory, disk and temperature. Nothing runs on its own: a visible System widget calls sample().
Singleton {
    id: root
    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property int temp: 0
    property var last: null
    property double diskAt: 0
    property string tempPath: ""
    readonly property real mem: memTotal > 0 ? memUsed / memTotal : 0
    readonly property real disk: diskTotal > 0 ? diskUsed / diskTotal : 0

    function sample() {
        stat.reload()
        const f = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
        const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4]
        if (last && total - last.total > 0) cpu = 1 - (idle - last.idle) / (total - last.total)
        if (!last || total - last.total > 50) last = { total: total, idle: idle }

        meminfo.reload()
        const m = meminfo.text()
        const kb = k => { const r = m.match(new RegExp(k + ":\\s+(\\d+)")); return r ? Number(r[1]) * 1024 : 0 }
        memTotal = kb("MemTotal")
        memUsed = memTotal - kb("MemAvailable")

        if (tempPath) { therm.reload(); temp = Math.round(Number(therm.text()) / 1000) }
        if (Date.now() - diskAt > 60000 && !df.running) { diskAt = Date.now(); df.running = true }
    }

    FileView { id: stat; path: "/proc/stat"; blockAllReads: true }
    FileView { id: meminfo; path: "/proc/meminfo"; blockAllReads: true }
    FileView { id: therm; path: root.tempPath; blockAllReads: true; printErrors: false }

    Process {
        id: df
        command: ["df", "-B1", "--output=used,avail", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n").pop().trim().split(/\s+/).map(Number)
                root.diskUsed = f[0]
                root.diskTotal = f[0] + f[1]
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type)\" = x86_pkg_temp ] && echo $z/temp; done"]
        stdout: StdioCollector { onStreamFinished: root.tempPath = text.trim().split("\n")[0] }
    }
}
