// Porsche RetroWave: a curved digital rev counter over a road that moves with the CPU load.
// Music makes the rev counter dance and the road glow; the lit part stays the CPU load.
// The weather on the road is the one outside.
import QtQuick
import QtQuick.Shapes
import qs
import qs.styles
import qs.services

Item {
    id: root
    required property var scene
    readonly property var c: scene.colors

    readonly property int segments: 60
    // At the start the counter sweeps to the red line and back, then shows the CPU.
    readonly property real sweep: Math.pow(Math.sin(Math.PI * scene.intro), 1.5)
    readonly property int lit: Math.round(Math.max(scene.intro < 0.5 ? 0 : scene.cpu, sweep) * segments)
    readonly property real redline: 0.8
    // The rev counter lies on a wide arc, centred far below the panel.
    readonly property real arcX: width / 2
    readonly property real arcRadius: 1130
    readonly property real arcY: 26 + arcRadius
    readonly property real arcSpan: 21          // degrees to each side
    readonly property real horizon: 140

    // Red zone: begins above the red line and ends a little below it, so that a load
    // near the line does not make it flicker.
    property bool hot: false
    function judge(): void { if (scene.cpu > redline) hot = true; else if (scene.cpu < 0.75) hot = false; }
    Component.onCompleted: judge()
    Connections { target: root.scene; function onCpuChanged(): void { root.judge(); } }
    property real heat: hot ? 1 : 0
    Behavior on heat { NumberAnimation { duration: Theme.slow } }
    // One calm pulse per second. Both stand still with the scene's clock.
    readonly property real pulse: heat * (0.6 + 0.4 * Math.sin(scene.time * 2 * Math.PI))
    readonly property bool shaking: heat > 0 && scene.running && !Config.reducedMotion
    transform: Translate {   // at most 2 px from its place
        x: root.shaking ? 1.6 * root.heat * Math.sin(root.scene.time * 41) : 0
        y: root.shaking ? 1.1 * root.heat * Math.sin(root.scene.time * 29 + 1) : 0
    }

    // Binnacle
    component Hood: ShapePath {
        id: hood
        readonly property real r: root.arcRadius + 15
        readonly property real a: 22.6 * Math.PI / 180
        fillColor: "transparent"
        joinStyle: ShapePath.RoundJoin
        startX: root.arcX - r * Math.sin(a); startY: root.arcY - r * Math.cos(a)
        PathAngleArc { centerX: root.arcX; centerY: root.arcY; radiusX: hood.r; radiusY: hood.r; startAngle: 270 - 22.6; sweepAngle: 45.2; moveToStart: false }
        PathLine { x: root.width - 4; y: 222 }
        PathQuad { x: root.width - 36; y: 254; controlX: root.width - 2; controlY: 254 }
        PathLine { x: 36; y: 254 }
        PathQuad { x: 4; y: 222; controlX: 2; controlY: 254 }
        PathLine { x: root.arcX - hood.r * Math.sin(hood.a); y: root.arcY - hood.r * Math.cos(hood.a) }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Hood {
            strokeWidth: 1.5
            strokeColor: Theme.alpha(root.c.primary, 0.45)
            fillGradient: LinearGradient {
                y1: 0; y2: root.height
                GradientStop { position: 0; color: Qt.tint(Theme.alpha(root.c.background, 0.93), Theme.alpha(root.c.tertiary, 0.10)) }
                GradientStop { position: 1; color: Theme.alpha(root.c.background, 0.86) }
            }
        }
    }
    Shape {   // the edge in the red zone; its light is left out without a GPU
        anchors.fill: parent
        visible: root.heat > 0
        opacity: root.pulse
        preferredRendererType: Shape.CurveRenderer
        Hood { strokeWidth: 2.5; strokeColor: root.c.secondary }
        Hood { strokeWidth: Config.lite ? -1 : 7; strokeColor: Theme.alpha(root.c.secondary, 0.35) }
    }

    // Glow on the horizon, breathing slowly
    Shape {
        x: root.width / 2 - 230; y: root.horizon - 70
        width: 460; height: 140
        opacity: 0.55 + 0.12 * Math.sin(root.scene.time * 0.9) + 0.3 * root.scene.cpu + 0.4 * root.scene.audio
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: 230; centerY: 70; focalX: 230; focalY: 70; centerRadius: 70
                GradientStop { position: 0; color: Theme.alpha(root.c.primary, 0.32) }
                GradientStop { position: 0.5; color: Theme.alpha(root.c.tertiary, 0.12) }
                GradientStop { position: 1; color: Theme.alpha(root.c.tertiary, 0) }
            }
            PathRectangle { width: 460; height: 140 }
        }
    }

    // Road: fixed lines to the vanishing point, cross lines that come closer
    Item {
        id: road
        x: root.width / 2; y: root.horizon
        readonly property real depth: 112
        function half(p: real): real { return 96 + 170 * p; }
        Shape {
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.2
                fillColor: "transparent"
                strokeColor: Theme.alpha(root.c.tertiary, 0.42)
                PathMultiline {
                    paths: [-1, -0.66, -0.33, 0.33, 0.66, 1].map(k => [Qt.point(k * road.half(0), 0), Qt.point(k * road.half(1), road.depth)])
                }
            }
        }
        Repeater {
            model: 7
            Rectangle {
                required property int index
                readonly property real p: Math.pow((index + root.scene.distance * 1.5) % 7 / 7, 2.2)
                y: p * road.depth
                x: -width / 2
                width: 2 * road.half(p)
                height: 1 + 1.2 * p
                antialiasing: true
                color: root.c.primary
                opacity: Math.min(1, p * 8) * (0.5 + 0.5 * root.scene.audio)
            }
        }
        Rectangle {
            x: -200; width: 400; height: 1.5
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(root.c.primary, 0) }
                GradientStop { position: 0.5; color: root.c.primary }
                GradientStop { position: 1; color: Theme.alpha(root.c.primary, 0) }
            }
        }
    }

    RoadWeather { x: road.x; y: road.y; scene: root.scene; road: road }

    // Speed lines, leaving the centre to both sides
    Repeater {
        model: 8
        Rectangle {
            required property int index
            readonly property int side: index % 2 ? 1 : -1
            readonly property real p: (index * 0.37 + root.scene.distance * (0.22 + index * 0.02)) % 1
            width: 24 + 70 * p
            height: 1.5
            x: root.width / 2 + side * (120 + 250 * p) - width / 2
            y: 108 + (index * 5) % 8 * 3.4
            opacity: Math.sin(p * Math.PI) * Math.min(1, 0.25 + 0.6 * root.scene.cpu + 0.5 * root.scene.audio)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: side < 0 ? 0 : 1; color: root.c.primary }
                GradientStop { position: side < 0 ? 1 : 0; color: Theme.alpha(root.c.tertiary, 0) }
            }
        }
    }

    // Rev counter
    Repeater {
        model: root.segments
        Item {
            id: segment
            required property int index
            readonly property real p: index / (root.segments - 1)
            readonly property bool on: index < root.lit
            readonly property color tone: p >= root.redline ? root.c.secondary
                : Qt.tint(root.c.tertiary, Theme.alpha(root.c.primary, Math.min(1, p / 0.6)))
            // 0..1, a different share of the beat for every segment
            readonly property real dance: root.scene.audio * (0.5 + 0.5 * Math.sin(index * 0.9 + root.scene.time * 5) * Math.cos(index * 0.37 - root.scene.time * 3))
            x: root.arcX; y: root.arcY
            rotation: -root.arcSpan + 2 * root.arcSpan * p
            transformOrigin: Item.TopLeft
            Rectangle {
                x: -4.5; y: -root.arcRadius - 9 * segment.dance
                width: 9
                height: 15 + 23 * segment.p + 9 * segment.dance
                radius: 2
                antialiasing: true
                color: segment.on ? segment.tone : Theme.alpha(segment.tone, 0.17 + 0.38 * segment.dance)
                border.width: segment.index === root.lit - 1 ? 1.5 : 0
                border.color: root.c.text
            }
        }
    }
    Repeater {
        model: 6
        Label {
            required property int index
            readonly property real p: index / 5
            readonly property real a: (-root.arcSpan + 2 * root.arcSpan * p) * Math.PI / 180
            readonly property real r: root.arcRadius - 27 - 23 * p
            x: root.arcX + r * Math.sin(a) - width / 2
            y: root.arcY - r * Math.cos(a) - height / 2
            text: index * 2
            font { pixelSize: 13; weight: Font.Bold; italic: true }
            color: p >= root.redline ? root.c.secondary : root.c.muted
        }
    }

    // CPU
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 124
        spacing: 5
        Label { id: big; text: Math.round(root.scene.cpu * 100); color: root.c.text; font { pixelSize: 86; weight: Font.Black; italic: true; letterSpacing: -4 } }
        Column {
            anchors { bottom: parent.bottom; bottomMargin: 20 }
            Label { text: "%"; color: root.c.primary; font { pixelSize: 24; weight: Font.Bold; italic: true } }
            Label { text: "CPU"; color: root.c.text; font { pixelSize: 12; weight: Font.Bold; italic: true; letterSpacing: 2 } }
        }
    }

    component Readout: Item {
        id: readout
        property string label
        property string value
        property real level
        property real redline: 0.88
        width: 178; height: 40
        Label { text: readout.label; color: root.c.muted; font { pixelSize: 11; weight: Font.Bold; italic: true; letterSpacing: 2 } anchors.baseline: number.baseline }
        Label { id: number; anchors.right: parent.right; mono: true; text: readout.value; color: root.c.text; font { pixelSize: 16; weight: Font.Bold } }
        Row {
            y: 27
            spacing: 3
            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.45, 0, 4, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    width: 8.3; height: 8
                    antialiasing: true
                    color: index >= Math.round(readout.level * 16) ? Theme.alpha(root.c.text, 0.10)
                        : index / 16 >= readout.redline ? root.c.secondary
                        : Qt.tint(root.c.tertiary, Theme.alpha(root.c.primary, index / 15))
                }
            }
        }
    }
    Readout { x: 42; y: 158; label: "MEM"; value: root.scene.memoryText; level: SystemStats.memory }
    Readout { x: 42; y: 204; label: "DISK"; value: SystemStats.diskFree + " free"; level: SystemStats.disk }
    Readout { x: root.width - 220; y: 158; label: root.scene.loadLabel; value: root.scene.loadText; level: root.scene.loadLevel; redline: 0.76 }

    // CPU over the last 80 seconds
    Item {
        id: trace
        x: root.width - 220; y: 212
        width: 178; height: 30
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.alpha(root.c.text, 0.14) }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.8
                strokeColor: root.c.primary
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                PathPolyline { path: root.scene.history.map((v, i, all) => Qt.point(i / (all.length - 1) * trace.width, (1 - v) * (trace.height - 3) + 1)) }
            }
        }
        Label { text: "TELEMETRY"; color: root.c.muted; font { pixelSize: 9; weight: Font.Bold; italic: true; letterSpacing: 2 } y: -9 }
    }
}
