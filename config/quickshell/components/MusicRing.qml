// A ring that moves with the music: each beat starts at the top and runs down both
// sides, while the cover in the middle pulses. Listens only while `playing`.
import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs
import qs.styles
import qs.services

Item {
    id: root
    property bool playing: false
    property string artUrl: ""
    property string shownArt: artUrl   // follows after a short fade-out
    onArtUrlChanged: artSwap.restart()
    Timer { id: artSwap; interval: Theme.normal; onTriggered: root.shownArt = root.artUrl }
    readonly property bool active: playing && !Config.reducedMotion
    readonly property int steps: 26              // from the top to the bottom, on each side
    property var levels: Array(steps).fill(0)    // 0-1, newest first
    property real loudest: 0      // since the last step
    property real reference: 0.1  // recent maximum and minimum: the ring shows what lies
    property real quietest: 0     // between them, so loud and quiet songs both move it
    property real average: 0      // a beat is what rises above this
    property real pulse: 0
    property real turn: 0

    PwNodePeakMonitor {
        node: Audio.sink
        enabled: root.active
        onPeakChanged: root.loudest = Math.max(root.loudest, peak)
    }
    Timer {
        interval: Config.lite ? 50 : 25
        repeat: true
        // After a pause it runs on until the last wave has left the ring.
        running: root.active || root.pulse > 0 || root.levels.some(l => l > 0)
        onTriggered: {
            const time = interval / 50;
            const peak = root.active ? root.loudest : 0;
            root.loudest = 0;
            root.reference = Math.max(0.02, peak, root.reference * Math.pow(0.985, time));
            root.quietest = Math.min(peak, root.quietest + (root.reference - root.quietest) * 0.02 * time);
            const range = Math.max(root.reference * 0.25, root.reference - root.quietest);
            // Mostly the rhythm, partly the loudness, so a long steady note keeps the ring open.
            const level = peak < 0.001 ? 0 : 0.7 * Math.pow(Math.min(1, (peak - root.quietest) / range), 1.5) + 0.3 * Math.pow(peak / root.reference, 3);
            const beat = Math.min(1, Math.max(0, level - root.average) * 2.2);
            root.average += (level - root.average) * 0.15 * time;
            const pulse = Math.max(beat, root.pulse * Math.pow(0.8, time));
            root.pulse = pulse < 0.01 ? 0 : pulse;
            const fade = Math.pow(0.975, time);
            root.levels = [Math.min(1, level * 0.55 + beat * 0.45), ...root.levels.slice(0, -1).map(l => l < 0.01 ? 0 : l * fade)];
            if (root.active) root.turn = (root.turn + 0.006 * time * (1 + 3 * root.pulse)) % (2 * Math.PI);
            ring.requestPaint();
        }
    }

    Canvas {
        id: ring
        anchors.fill: parent
        readonly property color from: Theme.pink
        readonly property color to: Theme.purple
        onFromChanged: requestPaint()
        onToChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"), size = Math.min(width, height), r = size * 0.335;
            c.reset();
            c.translate(width / 2, height / 2);
            c.lineCap = "round";

            // Rays
            c.lineWidth = size * 0.02;
            for (let i = 0; i < root.steps; i++) {
                const along = i / (root.steps - 1), angle = Math.PI * (i + 0.5) / root.steps;
                const length = size * (0.008 + 0.145 * root.levels[i]);
                c.strokeStyle = Theme.alpha(Qt.tint(from, Theme.alpha(to, along)), 0.45 + 0.55 * root.levels[i]);
                c.beginPath();
                for (const side of [-1, 1]) {
                    const x = side * Math.sin(angle), y = -Math.cos(angle);
                    c.moveTo(x * r, y * r);
                    c.lineTo(x * (r + length), y * (r + length));
                }
                c.stroke();
            }

            // Around the cover: a soft light, and two arcs that turn slowly
            const inner = size * (0.272 + 0.03 * root.pulse);
            const light = c.createRadialGradient(0, 0, 0, 0, 0, inner);
            light.addColorStop(0, Theme.alpha(from, 0.10 + 0.45 * root.pulse));
            light.addColorStop(1, Theme.alpha(to, 0.06 + 0.16 * root.pulse));
            c.fillStyle = light;
            c.beginPath();
            c.arc(0, 0, inner, 0, 2 * Math.PI);
            c.fill();
            c.lineWidth = size * 0.018;
            for (const [color, start] of [[from, 0], [to, Math.PI]]) {
                c.strokeStyle = color;
                c.beginPath();
                c.arc(0, 0, inner, root.turn + start + 0.2, root.turn + start + Math.PI - 0.2);
                c.stroke();
            }
        }
    }
    // The cover of the song, or a note when it has none
    ClippingRectangle {
        anchors.centerIn: parent
        width: Math.round(root.width * 0.5); height: width
        radius: width / 2
        color: Theme.surfaceAlt
        scale: 1 + 0.07 * root.pulse
        Glyph { anchors.centerIn: parent; text: Icons.music; font.pixelSize: root.height * 0.17; color: Theme.alpha(Theme.purple, 0.7) }
        Image {
            anchors.fill: parent
            source: root.shownArt
            opacity: status === Image.Ready && !artSwap.running ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.normal } }
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize { width: 160; height: 160 }
        }
    }
}
