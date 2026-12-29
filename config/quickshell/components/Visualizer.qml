// Level history of the default output as small bars; listens only while `playing`.
import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.styles
import qs.services

Row {
    id: root
    property bool playing: false
    property int count: 18
    property var levels: Array(count).fill(0)   // 0-1, newest last
    property real loudest: 0      // since the last step
    property real reference: 0.1  // recent maximum, so quiet volumes still show

    height: 24
    spacing: 3
    opacity: playing ? 0.85 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
    onPlayingChanged: { loudest = 0; levels = Array(count).fill(0); }

    PwNodePeakMonitor {
        node: Audio.sink
        enabled: root.playing
        onPeakChanged: root.loudest = Math.max(root.loudest, peak)
    }
    Timer {
        interval: Config.lite ? 125 : 70   // fewer steps when the CPU is drawing
        repeat: true
        running: root.playing
        onTriggered: {
            const level = root.loudest;
            root.loudest = 0;
            root.reference = Math.max(0.02, level, root.reference * 0.985);
            // Silence that has already scrolled through needs no redraw.
            if (level < 0.001 && !root.levels.some(l => l > 0)) return;
            root.levels = [...root.levels.slice(1), level < 0.001 ? 0 : Math.pow(level / root.reference, 1.8)];
        }
    }
    Repeater {
        model: root.count
        Rectangle {
            required property int index
            anchors.verticalCenter: parent.verticalCenter
            width: 3; radius: 1.5
            height: 3 + 21 * root.levels[index]
            color: Qt.tint(Theme.purple, Theme.alpha(Theme.pink, index / (root.count - 1)))
            Behavior on height { enabled: !Config.lite; NumberAnimation { duration: 70 } }
        }
    }
}
