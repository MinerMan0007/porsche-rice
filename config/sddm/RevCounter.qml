// Porsche RetroWave: the rev counter of RacingDash.qml. Every key raises the revs,
// a wrong password sends them to zero with a red edge and a short tremble.
import QtQuick
import QtQuick.Shapes
import "."

Item {
    id: root
    property real level: 0      // 0..1
    property bool failed: false

    readonly property int segments: 60
    readonly property int lit: Math.round(Math.max(0, Math.min(1, revs)) * segments)
    readonly property real redline: 0.8
    readonly property real arcX: width / 2
    readonly property real arcRadius: 1130
    readonly property real arcY: 26 + arcRadius
    readonly property real arcSpan: 21          // degrees to each side
    readonly property real horizon: 176

    property real revs: level
    Behavior on revs { NumberAnimation { duration: Look.normal; easing { type: Easing.OutBack; overshoot: 2.2 } } }
    property real heat: failed ? 1 : 0
    Behavior on heat { NumberAnimation { duration: Look.normal } }
    onFailedChanged: if (failed && !Look.still) shake.restart()
    NumberAnimation { id: shake; target: tremble; property: "left"; from: 1; to: 0; duration: 520 }
    transform: Translate {
        id: tremble
        property real left: 0
        x: 5 * left * Math.sin(left * 47)
        y: 1.5 * left * Math.sin(left * 31)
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
            strokeColor: Look.alpha(Look.primary, 0.6)
            fillGradient: LinearGradient {
                y1: 0; y2: root.height
                GradientStop { position: 0; color: Qt.tint(Look.alpha(Look.background, 0.93), Look.alpha(Look.tertiary, 0.10)) }
                GradientStop { position: 1; color: Look.alpha(Look.background, 0.86) }
            }
        }
    }
    Shape {
        anchors.fill: parent
        visible: root.heat > 0
        opacity: root.heat
        preferredRendererType: Shape.CurveRenderer
        Hood { strokeWidth: 2.5; strokeColor: Look.secondary }
        Hood { strokeWidth: 7; strokeColor: Look.alpha(Look.secondary, 0.3) }
    }

    // Road
    Item {
        id: road
        x: root.width / 2; y: root.horizon
        readonly property real depth: 78
        function half(p: real): real { return 190 + 220 * p; }
        Shape {
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.2
                fillColor: "transparent"
                strokeColor: Look.alpha(Look.tertiary, 0.5)
                PathMultiline {
                    paths: [-1, -0.75, -0.5, 0.5, 0.75, 1].map(k => [Qt.point(k * road.half(0), 0), Qt.point(k * road.half(1), road.depth)])
                }
            }
        }
        Repeater {
            model: 4
            Rectangle {
                required property int index
                readonly property real p: Math.pow((index + 1) / 5.4, 1.5)
                y: p * road.depth
                x: -width / 2
                width: 2 * road.half(p)
                height: 1 + 1.2 * p
                color: Look.primary
                opacity: 0.55
            }
        }
        Rectangle {
            x: -330; width: 660; height: 1.5
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Look.alpha(Look.primary, 0) }
                GradientStop { position: 0.5; color: Look.primary }
                GradientStop { position: 1; color: Look.alpha(Look.primary, 0) }
            }
        }
    }

    Repeater {
        model: root.segments
        Item {
            id: segment
            required property int index
            readonly property real p: index / (root.segments - 1)
            readonly property bool on: index < root.lit
            readonly property color tone: p >= root.redline ? Look.secondary
                : Qt.tint(Look.tertiary, Look.alpha(Look.primary, Math.min(1, p / 0.6)))
            x: root.arcX; y: root.arcY
            rotation: -root.arcSpan + 2 * root.arcSpan * p
            transformOrigin: Item.TopLeft
            Rectangle {
                x: -4.5; y: -root.arcRadius
                width: 9
                height: 15 + 23 * segment.p
                radius: 2
                antialiasing: true
                color: segment.on ? segment.tone : Look.alpha(segment.tone, 0.17)
                border.width: segment.index === root.lit - 1 ? 1.5 : 0
                border.color: Look.text
            }
        }
    }
    Repeater {
        model: Look.factor < 0.6 ? 0 : 6   // too small to read, and in the way
        Label {
            required property int index
            readonly property real p: index / 5
            readonly property real a: (-root.arcSpan + 2 * root.arcSpan * p) * Math.PI / 180
            readonly property real r: root.arcRadius - 27 - 23 * p
            x: root.arcX + r * Math.sin(a) - width / 2
            y: root.arcY - r * Math.cos(a) - height / 2
            text: index * 2
            font { pixelSize: 13; weight: Font.Bold; italic: true }
            color: p >= root.redline ? Look.secondary : Look.muted
        }
    }
}
