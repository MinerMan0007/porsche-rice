pragma Singleton
// Picks the most relevant MPRIS player: a playing one, otherwise the first.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root
    readonly property var players: Mpris.players.values
    readonly property MprisPlayer active: players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property real progress: active && active.lengthSupported && active.length > 0 ? Math.min(1, active.position / active.length) : 0

    function time(s: real): string {
        const t = Math.max(0, Math.floor(s));
        return Math.floor(t / 60) + ":" + String(t % 60).padStart(2, "0");
    }

    // MPRIS does not push position updates, so re-read it once a second.
    Timer {
        interval: 1000; repeat: true
        running: root.active?.isPlaying ?? false
        onTriggered: root.active.positionChanged()
    }
}
