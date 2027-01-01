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
    readonly property bool music: Players.active?.isPlaying ?? false
    property real audio: 0            // 0..1, output level while something plays
    property real loudest: 0          // since the last tick
    property real reference: 0.1      // recent maximum, so quiet volumes still show
    // Weather outside; without a forecast it is dry and the clock decides on night.
    readonly property int weatherCode: Weather.data?.current.weather_code ?? 0
    readonly property bool storm: weatherCode >= 95
    readonly property bool snow: Weather.snowy(weatherCode)
    readonly property bool rain: storm || (weatherCode >= 51 && !snow)
    readonly property bool fog: weatherCode === 45 || weatherCode === 48
    // Drizzle and light showers are thin; heavy rain and storms are dense.
    readonly property real rainfall: !rain && !snow ? 0 : weatherCode <= 55 || [61, 71, 80, 85].includes(weatherCode) ? 0.5
        : storm || [65, 75, 82, 86].includes(weatherCode) ? 1 : 0.75
    readonly property bool night: Weather.data ? Weather.data.current.is_day === 0 : Time.now.getHours() < 7 || Time.now.getHours() >= 19
    property var history: Array(40).fill(0)   // CPU, one value every 2 s

    readonly property bool hot: SystemStats.hasTemperature
    readonly property real loadLevel: Math.min(1, hot ? SystemStats.temperature / 110 : SystemStats.load / SystemStats.cores)
    readonly property string loadLabel: hot ? "TEMP" : "LOAD"
    readonly property string loadText: hot ? Math.round(SystemStats.temperature) + "°C" : SystemStats.load.toFixed(2)
    readonly property string memoryText: SystemStats.memoryUsedGiB.toFixed(1) + "/" + Math.round(SystemStats.memoryTotalGiB) + "G"

    // Runs 0 to 1 once for every new visual: ignition, or the city lights coming on.
    property real intro: 1
    SequentialAnimation {
        id: start
        PropertyAction { target: root; property: "intro"; value: Config.reducedMotion ? 1 : 0 }
        PauseAnimation { duration: Config.reducedMotion ? 0 : 1100 }   // the theme transition covers the screen
        NumberAnimation { target: root; property: "intro"; to: 1; duration: Config.reducedMotion ? 0 : 1500 }
    }

    // `colors` is a copy, so the old visual keeps its own colours while it fades out.
    readonly property var live: ({ id: Theme.current, background: Theme.background, primary: Theme.pink, secondary: Theme.red,
                                   tertiary: Theme.purple, text: Theme.text, muted: Theme.muted })
    property var colors: live
    // Themes not listed here get the dashboard, in their own colours.
    readonly property var visuals: ({ "night-harbor": city })

    function show(): void {
        if (colors.id !== live.id || !visual.sourceComponent) start.restart();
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
        running: root.running && !Config.reducedMotion
        onTriggered: {
            const dt = interval / 1000;
            root.time += dt;
            root.distance += dt * (0.25 + 1.6 * root.cpu);
            const gap = SystemStats.cpu - root.cpu;
            root.cpu = Math.abs(gap) < 0.002 ? SystemStats.cpu : root.cpu + gap * Math.min(1, dt * 4);
            // Rises at once and falls slowly, like a level meter.
            root.reference = Math.max(0.02, root.loudest, root.reference * (1 - 0.15 * dt));
            const level = meter.enabled && root.loudest > 0.001 ? Math.pow(root.loudest / root.reference, 1.6) : 0;
            root.loudest = 0;
            root.audio = level > root.audio ? level : Math.max(level, root.audio - dt * 1.8);
        }
    }
    Connections {
        target: SystemStats
        enabled: !root.running || Config.reducedMotion
        function onCpuChanged(): void { root.cpu = SystemStats.cpu; }
    }
    Timer {
        interval: 2000; repeat: true; running: true
        onTriggered: root.history = [...root.history.slice(1), SystemStats.cpu]
    }
    PwNodePeakMonitor {
        id: meter
        node: Audio.sink
        enabled: root.running && root.music
        onPeakChanged: root.loudest = Math.max(root.loudest, peak)
    }
}
