pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property string deviceName: sink ? (sink.description || sink.nickname || sink.name) : ""

    readonly property string iconName: {
        if (muted || volume <= 0.001) return "status/audio-volume-muted-symbolic"
        if (volume < 0.34) return "status/audio-volume-low-symbolic"
        if (volume < 0.67) return "status/audio-volume-medium-symbolic"
        return "status/audio-volume-high-symbolic"
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    function setVolume(v) {
        if (!sink || !sink.audio) return
        sink.audio.muted = false
        sink.audio.volume = Math.max(0, Math.min(1, v))
    }
    function step(delta) { setVolume(volume + delta) }
    function toggleMute() { if (sink && sink.audio) sink.audio.muted = !sink.audio.muted }
}
