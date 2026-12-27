pragma Singleton
// Default PipeWire output and input.
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.styles

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool available: sink?.ready && sink?.audio ? true : false
    readonly property bool micAvailable: source?.ready && source?.audio ? true : false
    readonly property real volume: available ? sink.audio.volume : 0
    readonly property bool muted: available ? sink.audio.muted : true
    readonly property real micVolume: micAvailable ? source.audio.volume : 0
    readonly property bool micMuted: micAvailable ? source.audio.muted : true
    readonly property string icon: muted || volume <= 0 ? Icons.volumeOff : volume < 0.5 ? Icons.volumeLow : Icons.volumeHigh

    function setVolume(v: real): void {
        if (!available) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }
    function toggleMute(): void { if (available) sink.audio.muted = !sink.audio.muted; }
    function setMicVolume(v: real): void {
        if (!micAvailable) return;
        source.audio.muted = false;
        source.audio.volume = Math.max(0, Math.min(1, v));
    }
    function toggleMic(): void { if (micAvailable) source.audio.muted = !source.audio.muted; }

    // Volume properties are only valid while the node is tracked.
    PwObjectTracker { objects: [root.sink, root.source].filter(n => n) }
}
