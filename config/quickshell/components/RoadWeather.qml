// The weather outside on the RetroWave road: rain and snow come from the horizon
// towards the viewer, fog lies on the horizon, and a wet road mirrors the neon.
// The origin is the middle of the horizon, as for the road.
import QtQuick
import QtQuick.Shapes
import qs
import qs.styles

Item {
    id: root
    required property var scene
    required property var road           // for depth and half()
    readonly property real reach: 238   // to each side; the readouts begin there

    function noise(n: real): real { const v = Math.sin(n * 91.7 + 4.1) * 43758.5453; return v - Math.floor(v); }

    // Wet road: the neon above it, mirrored as soft columns of light that shimmer slowly
    Repeater {
        id: mirror
        model: root.scene.rain ? (Config.lite ? 6 : 10) : 0
        Shape {
            id: light
            required property int index
            readonly property color tone: [root.scene.colors.primary, root.scene.colors.tertiary, root.scene.colors.secondary][index % 3]
            readonly property real middle: 400 * (index + 0.5) / mirror.count - 200
            x: middle - 50 * squeeze.xScale
            y: Math.max(1, (Math.abs(middle) - 90) / 170 * root.road.depth)   // starts at the edge of the road
            width: 100; height: 100
            opacity: (0.55 + 0.45 * root.scene.rainfall) * (0.78 + 0.22 * Math.sin(root.scene.time * 1.7 + index * 2.4))
            transform: Scale { id: squeeze; xScale: 0.42 + 0.3 * root.noise(light.index); yScale: (root.road.depth - light.y) / 100 }
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: 50; centerY: 0; focalX: 50; focalY: 0; centerRadius: 50; focalRadius: 0
                    GradientStop { position: 0; color: Theme.alpha(light.tone, 0.6) }
                    GradientStop { position: 0.5; color: Theme.alpha(light.tone, 0.2) }
                    GradientStop { position: 1; color: Theme.alpha(light.tone, 0) }
                }
                PathRectangle { width: 100; height: 100 }
            }
        }
    }

    Repeater {
        model: Math.round((Config.lite ? 44 : 80) * root.scene.rainfall)
        Rectangle {
            required property int index
            readonly property bool snow: root.scene.snow
            readonly property real run: root.scene.time * (snow ? 0.13 + 0.09 * root.noise(index) : 0.75 + 0.5 * root.noise(index)) + root.noise(index + 30)
            readonly property real p: run % 1
            readonly property real near: Math.pow(p, 2.2)   // as the cross lines of the road
            readonly property real lane: 2.5 * root.noise(index * 3 + Math.floor(run) * 7) - 1.25   // a new place every time
            readonly property real lift: 46 * root.noise(index + 60)   // height above the road at the horizon
            readonly property real px: lane * root.road.half(near) + (snow ? 6 * near * Math.sin(root.scene.time * 0.9 + index) : 0)
            readonly property real py: root.road.depth * near - lift * (1 - near)
            x: px - width / 2
            y: py - height / 2
            width: snow ? 1.5 + 3 * near : 1 + 0.8 * near
            height: snow ? width : 5 + 22 * near
            radius: width / 2
            // Streaks point away from the horizon.
            rotation: snow ? 0 : -Math.atan2(lane * 170, root.road.depth + lift) * 180 / Math.PI
            antialiasing: true
            color: snow ? root.scene.colors.text : Qt.tint(root.scene.colors.primary, Theme.alpha(root.scene.colors.text, 0.55))
            // Fainter behind the CPU number, gone before the readouts
            opacity: Math.min(1, 7 * p, 7 * (1 - p)) * Math.max(0, Math.min(1, (root.reach - Math.abs(px)) / 40)) * (Math.abs(px) < 92 && py < 92 ? 0.3 : 0.8)
        }
    }

    Repeater {   // fog banks
        model: root.scene.fog ? (Config.lite ? 3 : 5) : 0
        Shape {
            required property int index
            x: -330 + (Config.lite ? 170 : 90) * index + 30 * Math.sin(root.scene.time * 0.14 + index * 2)
            y: -34 + (index % 2) * 14
            width: 320; height: 320
            transform: Scale { yScale: 0.19 }
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: 160; centerY: 160; focalX: 160; focalY: 160; centerRadius: 160
                    GradientStop { position: 0; color: Theme.alpha(root.scene.colors.muted, 0.5) }
                    GradientStop { position: 1; color: Theme.alpha(root.scene.colors.muted, 0) }
                }
                PathRectangle { width: 320; height: 320 }
            }
        }
    }
}
