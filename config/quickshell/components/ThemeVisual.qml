// The centrepiece of the desktop: one visual per theme, cross-faded on a switch.
// Holds what the visuals share: animation time, eased values and the colours.
import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.styles
import qs.services

Item {
    id: root
    implicitWidth: 930
    implicitHeight: 262

    property bool running: true       // false freezes the ambient movement
    property real time: 0             // seconds
    property real distance: 0         // grows faster under CPU load
    property real cpu: SystemStats.cpu
    property real audio: 0            // 0..1, output level while something plays
    property var history: Array(40).fill(0)   // CPU, one value every 2 s

    readonly property bool hot: SystemStats.hasTemperature
    readonly property real loadLevel: Math.min(1, hot ? SystemStats.temperature / 110 : SystemStats.load / SystemStats.cores)
    readonly property string loadLabel: hot ? "TEMP" : "LOAD"
    readonly property string loadText: hot ? Math.round(SystemStats.temperature) + "°C" : SystemStats.load.toFixed(2)
    readonly property string memoryText: SystemStats.memoryUsedGiB.toFixed(1) + "/" + Math.round(SystemStats.memoryTotalGiB) + "G"

    // `colors` is a copy, so the old visual keeps its own colours while it fades out.
    readonly property var live: ({ id: Theme.current, background: Theme.background, primary: Theme.pink, secondary: Theme.red,
                                   tertiary: Theme.purple, text: Theme.text, muted: Theme.muted })
    property var colors: live
    // Themes not listed here get the dashboard, in their own colours.
    readonly property var visuals: ({ "night-harbor": city })

    function show(): void {
        colors = live;
        visual.sourceComponent = visuals[colors.id] ?? dashboard;
    }
    Component.onCompleted: { show(); swap.start(); }
    onLiveChanged: if (visual.sourceComponent) swap.restart()

    SequentialAnimation {
        id: swap
        NumberAnimation { target: visual; property: "opacity"; to: 0; duration: Theme.normal; easing.type: Easing.InQuad }
        ScriptAction { script: root.show() }
        NumberAnimation { target: visual; property: "opacity"; to: 1; duration: Theme.slow; easing.type: Easing.OutCubic }
    }

    Loader { id: visual; anchors.fill: parent; opacity: 0 }
    Component { id: dashboard; RacingDash { scene: root } }
    Component { id: city; NeonCity { scene: root } }

    // One clock for all movement. Without a GPU it ticks slowly, as the CPU draws each frame.
    Timer {
        interval: Config.lite ? 100 : 33
        repeat: true
        running: root.running
        onTriggered: {
            const dt = interval / 1000;
            root.time += dt;
            root.distance += dt * (0.25 + 1.6 * root.cpu);
            const gap = SystemStats.cpu - root.cpu;
            root.cpu = Math.abs(gap) < 0.002 ? SystemStats.cpu : root.cpu + gap * Math.min(1, dt * 4);
            root.audio += ((peak.enabled ? Math.min(1, peak.peak * 1.4) : 0) - root.audio) * Math.min(1, dt * 5);
        }
    }
    Connections {
        target: SystemStats
        enabled: !root.running
        function onCpuChanged(): void { root.cpu = SystemStats.cpu; }
    }
    Timer {
        interval: 2000; repeat: true; running: true
        onTriggered: root.history = [...root.history.slice(1), SystemStats.cpu]
    }
    PwNodePeakMonitor {
        id: peak
        node: Audio.sink
        enabled: root.running && root.colors.id === "night-harbor" && (Players.active?.isPlaying ?? false)
    }
}
