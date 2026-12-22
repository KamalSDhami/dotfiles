pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// On-screen display for volume, brightness and mic mute. Nothing here listens to keys:
// it watches the real values (PipeWire through Audio, the backlight through udev + sysfs),
// so a change from any source shows it.
Singleton {
    id: root

    property string kind: "volume"   // volume | brightness | mic
    property real level: 0
    property bool muted: false
    property bool shown: false
    property bool sameKind: false    // true when the bar is already showing this kind, so its fill can glide
    property bool ready: false       // false during startup, so the first readings do not pop an OSD

    readonly property int holdMs: 1500

    function pulse(k, lvl, mute) {
        if (!ready) return
        sameKind = shown && kind === k
        kind = k
        level = Math.max(0, Math.min(1, lvl))
        muted = mute
        shown = true
        hide.restart()
    }

    Timer { id: hide; interval: root.holdMs; onTriggered: root.shown = false }
    Timer { interval: 2500; running: true; onTriggered: { root.ready = true; root.syncSilently() } }
    // a new default device reports its own values for a moment: learn them without showing anything
    Timer { id: settle; interval: 700; onTriggered: root.syncSilently() }

    property real lastVol: -1
    property bool lastMuted: false
    property real lastMic: -1
    property bool lastMicMuted: false
    property real lastBl: -1
    property var lastSink: null
    property var lastSource: null

    function syncSilently() {
        lastVol = Audio.volume; lastMuted = Audio.muted
        lastMic = Audio.micVolume; lastMicMuted = Audio.micMuted
        lastSink = Audio.sink; lastSource = Audio.source
    }

    function onVolume() {
        if (!ready) return
        if (Audio.sink !== lastSink) { lastSink = Audio.sink; lastVol = Audio.volume; lastMuted = Audio.muted; settle.restart(); return }
        if (settle.running) return
        const changed = Math.abs(Audio.volume - lastVol) > 0.0005 || Audio.muted !== lastMuted
        lastVol = Audio.volume; lastMuted = Audio.muted
        if (changed) pulse("volume", Audio.volume, Audio.muted)
    }
    function onMic() {
        if (!ready) return
        if (Audio.source !== lastSource) { lastSource = Audio.source; lastMic = Audio.micVolume; lastMicMuted = Audio.micMuted; settle.restart(); return }
        if (settle.running) return
        const changed = Math.abs(Audio.micVolume - lastMic) > 0.0005 || Audio.micMuted !== lastMicMuted
        lastMic = Audio.micVolume; lastMicMuted = Audio.micMuted
        if (changed) pulse("mic", Audio.micVolume, Audio.micMuted)
    }

    Connections {
        target: Audio
        function onVolumeChanged() { root.onVolume() }
        function onMutedChanged() { root.onVolume() }
        function onSinkChanged() { root.onVolume() }
        function onMicVolumeChanged() { root.onMic() }
        function onMicMutedChanged() { root.onMic() }
        function onSourceChanged() { root.onMic() }
    }

    // ---- backlight: udev announces every change (keys, brightnessctl, firmware), sysfs gives the value ----
    function readBacklight() { if (!bl.running) bl.running = true; else bl.again = true }
    Component.onCompleted: readBacklight()

    Process {
        id: bl
        property bool again: false
        command: ["sh", "-c", 'for d in /sys/class/backlight/*; do [ -r "$d/brightness" ] || continue; echo "$(cat "$d/brightness") $(cat "$d/max_brightness")"; break; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(" ")
                const max = parseInt(f[1])
                if (f.length < 2 || !(max > 0)) return
                const v = parseInt(f[0]) / max
                const prev = root.lastBl
                root.lastBl = v
                if (prev >= 0 && Math.abs(v - prev) > 0.0005) root.pulse("brightness", v, false)
            }
        }
        onExited: if (again) { again = false; running = true }
    }

    Process {
        id: watcher
        running: true
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser { onRead: line => { if (line.indexOf("(backlight)") >= 0) root.readBacklight() } }
        onExited: restart.start()
    }
    Timer { id: restart; interval: 3000; onTriggered: watcher.running = true }

    IpcHandler {
        target: "osd"
        function volume(): void { root.pulse("volume", Audio.volume, Audio.muted) }
        function brightness(): void { root.pulse("brightness", root.lastBl, false) }
        function mic(): void { root.pulse("mic", Audio.micVolume, Audio.micMuted) }
    }
}
