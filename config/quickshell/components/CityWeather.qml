// Rain, snow, fog and lightning over the Night Harbor skyline.
import QtQuick
import QtQuick.Shapes
import qs
import qs.styles

Item {
    id: root
    required property var scene
    property real ground: height          // where drops land
    readonly property int code: scene.weatherCode
    readonly property bool storm: code >= 95
    readonly property bool snow: (code >= 71 && code <= 77) || code === 85 || code === 86
    readonly property bool rain: storm || (code >= 51 && !snow)
    readonly property bool fog: code === 45 || code === 48
    // Drizzle and light showers are thin; heavy rain and storms are dense.
    readonly property real strength: !rain && !snow ? 0 : code <= 55 || code === 61 || code === 71 || code === 80 || code === 85 ? 0.5 : storm || code === 65 || code === 82 || code === 75 || code === 86 ? 1 : 0.75

    function noise(n: real): real { const v = Math.sin(n * 91.7 + 4.1) * 43758.5453; return v - Math.floor(v); }

    Repeater {
        model: Math.round((Config.lite ? 60 : 100) * root.strength)
        Rectangle {
            id: drop
            required property int index
            readonly property real fall: root.scene.time * (root.snow ? 0.10 + 0.08 * root.noise(index) : 0.9 + 0.7 * root.noise(index)) + root.noise(index + 30)
            readonly property real p: fall % 1
            readonly property real lane: root.noise(index * 3 + Math.floor(fall) * 7)   // a new place every time
            readonly property real depth: 0.4 + 0.6 * root.noise(index + 60)
            x: 40 + lane * (root.width - 80) + (root.snow ? 7 * Math.sin(root.scene.time * 0.7 + index) : -22 * p)
            y: p * (root.ground + 30 * depth) - height
            width: root.snow ? 1.5 + 2 * depth : 1.3
            height: root.snow ? width : 10 + 14 * depth
            radius: width / 2
            rotation: root.snow ? 0 : 6
            antialiasing: true
            color: root.snow ? root.scene.colors.text : Qt.tint(root.scene.colors.primary, Theme.alpha(root.scene.colors.text, 0.4))
            opacity: depth * Math.min(1, 6 * p, 6 * (1 - p)) * Math.min(1, x / 150, (root.width - x) / 150) * (root.snow ? 0.9 : 0.85)
        }
    }
    Repeater {   // fog banks
        model: root.fog ? 4 : 0
        Shape {
            required property int index
            x: root.width * (0.02 + 0.2 * index) + 50 * Math.sin(root.scene.time * 0.12 + index * 2)
            y: root.ground - 52 + (index % 2) * 24
            width: 320; height: 320
            transform: Scale { yScale: 0.2 }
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
    Rectangle {   // a soft flash every 13 s
        visible: root.storm
        anchors.fill: parent
        readonly property real t: root.scene.time % 13
        opacity: t < 0.7 ? 0.28 * (1 - t / 0.7) : 0
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.alpha(root.scene.colors.text, 0) }
            GradientStop { position: 0.6; color: root.scene.colors.tertiary }
            GradientStop { position: 1; color: Theme.alpha(root.scene.colors.text, 0) }
        }
    }
}
