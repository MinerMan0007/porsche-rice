// Covers the screen for a moment while the theme and the wallpaper change:
// a car rushing past for the dashboard themes, a signal glitch for Night Harbor.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.styles
import qs.services

PanelWindow {
    id: root
    property bool armed: false        // ignore the saved theme arriving at startup
    property real p: 0                // progress, 0..1
    readonly property bool glitch: Theme.current === "night-harbor"
    readonly property string title: (Themes.list.find(t => t.id === Theme.current)?.name ?? Theme.current).toUpperCase()
    readonly property real titleOpacity: ramp(0.2, 0.3) * (1 - ramp(0.66, 0.76))

    function ramp(from: real, to: real): real { const v = Math.max(0, Math.min(1, (p - from) / (to - from))); return v * v * (3 - 2 * v); }
    function noise(n: real): real { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); }

    anchors { top: true; bottom: true; left: true; right: true }
    visible: run.running
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Top   // stays below fullscreen windows
    WlrLayershell.namespace: "porsche-transition"

    Timer { interval: 2000; running: true; onTriggered: root.armed = true }
    Connections {
        target: Theme
        function onCurrentChanged(): void {
            if (!root.armed || Config.reducedMotion) return;
            run.from = run.running ? Math.min(root.p, 0.28) : 0;   // already covered: stay so
            run.restart();
        }
    }
    NumberAnimation { id: run; target: root; property: "p"; to: 1; duration: 1900 }

    Loader {
        anchors.fill: parent
        active: root.visible
        sourceComponent: root.glitch ? signal : rush
    }

    Component {
        id: rush
        Item {
            id: road
            clip: true
            // The slanted curtain enters from the right and leaves to the left.
            readonly property real slant: height * 0.35
            readonly property real span: width + 2 * slant
            Rectangle {
                id: curtain
                x: -road.slant + road.span * (1 - root.ramp(0, 0.24)) - road.span * root.ramp(0.66, 1)
                width: road.span; height: road.height
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.35, 0, road.slant / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                gradient: Gradient {
                    GradientStop { position: 0; color: Theme.background }
                    GradientStop { position: 0.55; color: Qt.tint(Theme.background, Theme.alpha(Theme.purple, 0.28)) }
                    GradientStop { position: 1; color: Theme.background }
                }
                Repeater {   // neon on both edges
                    model: [[0, 14, Theme.pink], [22, 5, Theme.red], [34, 2, Theme.purple]]
                    Item {
                        required property var modelData
                        anchors.fill: parent
                        Rectangle { x: -parent.modelData[0] - width; width: parent.modelData[1]; height: parent.height; color: parent.modelData[2] }
                        Rectangle { x: parent.width + parent.modelData[0]; width: parent.modelData[1]; height: parent.height; color: parent.modelData[2] }
                    }
                }
            }
            Repeater {
                model: 26
                Rectangle {
                    required property int index
                    readonly property real speed: 1.6 + 2.6 * root.noise(index)
                    readonly property color tone: [Theme.pink, Theme.purple, Theme.red][index % 3]
                    width: road.width * (0.18 + 0.4 * root.noise(index + 40))
                    height: 1.5 + 4 * Math.pow(root.noise(index + 80), 3)
                    radius: height / 2
                    y: road.height * (index + root.noise(index + 9)) / 26
                    x: road.width * 1.05 - ((root.p * speed + root.noise(index + 20)) % 1) * (road.width * 1.1 + width)
                    opacity: root.ramp(0.02, 0.2) * (1 - root.ramp(0.78, 0.97)) * 0.9
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: tone }
                        GradientStop { position: 1; color: Theme.alpha(tone, 0) }
                    }
                }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                x: (road.width - width) / 2 + 130 * (0.48 - root.p) * 2
                text: root.title
                opacity: root.titleOpacity
                font { pixelSize: road.height * 0.075; weight: Font.Black; italic: true; letterSpacing: 4 }
            }
        }
    }

    Component {
        id: signal
        Item {
            id: screenArea
            clip: true
            readonly property int slices: 18
            readonly property int step: Math.floor(root.p * 24)   // the glitch jumps, it does not glide
            Repeater {
                model: screenArea.slices
                Rectangle {
                    required property int index
                    readonly property real wait: 0.10 * root.noise(index)
                    readonly property int side: index % 2 ? 1 : -1
                    y: Math.floor(index * screenArea.height / screenArea.slices)
                    width: screenArea.width
                    height: Math.ceil(screenArea.height / screenArea.slices) + 1
                    x: side * screenArea.width * (1 - root.ramp(wait, wait + 0.13)) - side * screenArea.width * root.ramp(0.68 + wait, 0.88 + wait)
                    color: Qt.tint(Theme.background, Theme.alpha(index % 5 ? Theme.pink : Theme.purple, 0.05 + 0.07 * root.noise(index + 5)))
                    Rectangle { width: 5; height: parent.height; anchors.right: parent.side < 0 ? parent.right : undefined; color: parent.index % 3 ? Theme.pink : Theme.red }
                }
            }
            Repeater {   // torn signal
                model: 14
                Rectangle {
                    required property int index
                    readonly property real seed: index * 17 + screenArea.step * 5
                    x: screenArea.width * (root.noise(seed) * 1.2 - 0.2)
                    y: screenArea.height * root.noise(seed + 1)
                    width: screenArea.width * (0.04 + 0.3 * root.noise(seed + 2))
                    height: 2 + 20 * Math.pow(root.noise(seed + 3), 3)
                    color: [Theme.pink, Theme.red, Theme.purple][index % 3]
                    opacity: root.ramp(0.02, 0.12) * (1 - root.ramp(0.8, 0.95)) * (0.2 + 0.5 * root.noise(seed + 4))
                }
            }
            Repeater {   // the name, split into its colours
                model: [[-1, Theme.pink], [1, Theme.red], [0, Theme.text]]
                Label {
                    required property var modelData
                    readonly property real tear: root.noise(screenArea.step) > 0.6 ? 16 : 4
                    x: (screenArea.width - width) / 2 + modelData[0] * tear
                    y: (screenArea.height - height) / 2 + modelData[0] * 2
                    text: root.title
                    color: modelData[1]
                    opacity: root.titleOpacity * (modelData[0] ? 0.75 : 1)
                    font { pixelSize: screenArea.height * 0.07; weight: Font.Black; letterSpacing: 14 }
                }
            }
        }
    }
}
