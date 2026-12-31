// Night Harbor: a holographic skyline on the water. Four towers light up with the
// system values; the waves follow the sound, and the weather is the one outside.
import QtQuick
import QtQuick.Shapes
import qs.styles
import qs.services

Item {
    id: root
    required property var scene
    readonly property var c: scene.colors
    readonly property real water: 198

    function noise(n: real): real { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); }
    function edge(x: real): real { return Math.max(0, Math.min(1, Math.min(x, width - x) / 150)); }   // fades both ends

    Connections {
        target: root.scene
        function onColorsChanged(): void { far.requestPaint(); near.requestPaint(); }
        function onNightChanged(): void { near.requestPaint(); }
    }

    // Haze and far skyline, painted once
    Canvas {
        id: far
        anchors.fill: parent
        onPaint: {
            const g = getContext("2d");
            g.reset();
            g.save();
            g.translate(width / 2, 150);
            g.scale(width / 2, 112);
            const haze = g.createRadialGradient(0, 0, 0, 0, 0, 1);
            haze.addColorStop(0, Theme.alpha(root.c.background, 0.88));
            haze.addColorStop(0.6, Theme.alpha(root.c.background, 0.62));
            haze.addColorStop(1, Theme.alpha(root.c.background, 0));
            g.fillStyle = haze;
            g.fillRect(-1, -1, 2, 2);
            g.restore();
            for (let x = 30, i = 0; x < width - 40; i++) {
                const w = 18 + 26 * root.noise(i), h = (38 + 82 * root.noise(i + 50)) * (0.45 + 0.55 * root.edge(x));
                const f = g.createLinearGradient(0, root.water - h, 0, root.water);
                f.addColorStop(0, Theme.alpha(root.c.tertiary, 0.34 * root.edge(x + w / 2)));
                f.addColorStop(1, Theme.alpha(root.c.primary, 0.06 * root.edge(x + w / 2)));
                g.fillStyle = f;
                g.fillRect(x, root.water - h, w, h);
                x += w + 3;
            }
        }
    }

    // Air traffic between the two rows of buildings
    Repeater {
        model: 5
        Rectangle {
            required property int index
            readonly property bool west: index % 2 === 1
            readonly property real p: (index * 0.29 + root.scene.time * (0.016 + index * 0.004)) % 1
            x: (west ? 1 - p : p) * (root.width - width)
            y: 78 + index * 17 + 3 * Math.sin(p * 9)
            width: 30; height: 2; radius: 1
            opacity: root.edge(x + 15)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: west ? 0 : 1; color: west ? root.c.secondary : root.c.text }
                GradientStop { position: west ? 1 : 0; color: Theme.alpha(west ? root.c.secondary : root.c.primary, 0) }
            }
        }
    }

    // Near skyline with windows, and its reflection
    Canvas {
        id: near
        anchors.fill: parent
        onPaint: {
            const g = getContext("2d");
            g.reset();
            for (let x = 58, i = 0; x < width - 90; i++) {
                const w = 24 + 24 * root.noise(i + 7), a = root.edge(x + w / 2);
                const h = Math.round((22 + 62 * root.noise(i + 90)) * (0.5 + 0.5 * a));
                const top = root.water - h;
                g.fillStyle = Theme.alpha(root.c.background, 0.85 * a);
                g.fillRect(x, top, w, h);
                g.strokeStyle = Theme.alpha(i % 4 === 2 ? root.c.secondary : root.c.primary, 0.55 * a);
                g.lineWidth = 1;
                g.beginPath();
                g.moveTo(x + 0.5, root.water); g.lineTo(x + 0.5, top + 0.5); g.lineTo(x + w - 0.5, top + 0.5); g.lineTo(x + w - 0.5, root.water);
                if (i % 3 === 0) { g.moveTo(x + w / 2, top); g.lineTo(x + w / 2, top - 13); }
                g.stroke();
                for (let wy = top + 6, k = 0; wy < root.water - 5; wy += 7)
                    for (let wx = x + 5; wx < x + w - 5; wx += 6, k++) {
                        const n = root.noise(i * 31 + k);
                        if (n < (root.scene.night ? 0.42 : 0.74)) continue;   // more lights at night
                        g.fillStyle = Theme.alpha(n > 0.93 ? root.c.secondary : root.c.primary, (0.2 + 0.5 * root.noise(k + i)) * a);
                        g.fillRect(wx, wy, 3, 2.5);
                    }
                const r = g.createLinearGradient(0, root.water, 0, root.water + 46);
                r.addColorStop(0, Theme.alpha(i % 4 === 2 ? root.c.secondary : root.c.primary, 0.20 * a));
                r.addColorStop(1, Theme.alpha(root.c.primary, 0));
                g.fillStyle = r;
                g.fillRect(x + 2, root.water, w - 4, 46);
                x += w + 6;
            }
        }
    }

    CityWeather { anchors.fill: parent; scene: root.scene; ground: root.water }

    // A tower whose floors are the value, with its floating tag
    component Tower: Item {
        id: tower
        property string label
        property string value
        property real level
        property real redline: 0.88
        property int floors: 14
        property color tone: root.c.primary
        property real phase: 0
        // At the start the towers light up one after another, floor by floor.
        readonly property real power: Math.max(0, Math.min(1, root.scene.intro * 2 - x / root.width * 1.4))
        readonly property int lit: Math.round(Math.min(1, level) * floors * power)
        readonly property real rise: floors * 7 + 6
        width: 56
        y: root.water - rise
        height: rise

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(root.c.background, 0.94)
            border.width: 1.5
            border.color: Theme.alpha(tower.tone, 0.9)
        }
        Repeater {
            model: tower.floors
            Rectangle {
                required property int index
                x: 6; y: tower.rise - 8 - index * 7
                width: tower.width - 12; height: 4
                color: index >= tower.lit ? Theme.alpha(tower.tone, 0.13)
                    : index / tower.floors >= tower.redline ? root.c.secondary
                    : Qt.tint(root.c.tertiary, Theme.alpha(tower.tone, 0.25 + 0.75 * index / tower.floors))
            }
        }
        Rectangle {   // reflection
            y: tower.rise; width: parent.width; height: 48
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.alpha(tower.tone, 0.12 + 0.28 * tower.level) }
                GradientStop { position: 1; color: Theme.alpha(tower.tone, 0) }
            }
        }
        Rectangle { x: tower.width / 2; y: tag.y + tag.height; width: 1; height: -y; color: Theme.alpha(tower.tone, 0.8) }
        Item {
            id: tag
            width: Math.max(88, number.implicitWidth + 24); height: 41
            x: (tower.width - width) / 2
            y: -56 + 2.5 * Math.sin(root.scene.time * 0.8 + tower.phase)
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: 1.2
                    strokeColor: Theme.alpha(tower.tone, 0.75)
                    fillColor: Theme.alpha(root.c.background, 0.88)
                    PathPolyline { path: [Qt.point(0, 0), Qt.point(tag.width - 10, 0), Qt.point(tag.width, 10), Qt.point(tag.width, tag.height), Qt.point(10, tag.height), Qt.point(0, tag.height - 10), Qt.point(0, 0)] }
                }
            }
            Rectangle { width: 3; height: 16; color: tower.tone }
            Label { x: 11; y: 4; text: tower.label; color: tower.tone; font { pixelSize: 10; weight: Font.Bold; letterSpacing: 2 } }
            Label { id: number; x: 11; y: 16; mono: true; text: tower.value; color: root.c.text; font { pixelSize: 16; weight: Font.Bold } }
        }
    }
    Tower { x: 152; floors: 11; label: "DISK FREE"; value: SystemStats.diskFree; level: SystemStats.disk; tone: root.c.tertiary; phase: 1 }
    Tower { x: 292; floors: 15; label: "MEMORY"; value: root.scene.memoryText; level: SystemStats.memory; phase: 2.4 }
    Tower { x: 429; width: 72; floors: 19; label: "CPU"; value: Math.round(root.scene.cpu * 100) + "%"; level: root.scene.cpu; redline: 0.8 }
    Tower { x: 582; floors: 15; label: root.scene.loadLabel; value: root.scene.loadText; level: root.scene.loadLevel; redline: 0.76; phase: 3.7 }

    // Holographic sweep
    Rectangle {
        readonly property real p: root.scene.time / 11 % 1
        x: p * (root.width - width); y: 60
        width: 90; height: root.water - 60
        opacity: root.edge(x + 45) * 0.13
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.alpha(root.c.primary, 0) }
            GradientStop { position: 0.9; color: root.c.primary }
            GradientStop { position: 1; color: Theme.alpha(root.c.primary, 0) }
        }
    }

    // Shoreline and waves
    Rectangle {
        y: root.water; width: parent.width; height: 1.5
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.alpha(root.c.primary, 0) }
            GradientStop { position: 0.5; color: root.c.primary }
            GradientStop { position: 1; color: Theme.alpha(root.c.primary, 0) }
        }
    }
    Repeater {
        model: [root.c.primary, root.c.tertiary, root.c.secondary]
        Shape {
            id: wave
            required property int index
            required property color modelData
            y: root.water + 17 + index * 13
            width: root.width; height: 1
            opacity: 0.85 - index * 0.17
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                // A thin filled band, as strokes cannot fade out at the ends.
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: 60; x2: wave.width - 60; y1: 0; y2: 0
                    GradientStop { position: 0; color: Theme.alpha(wave.modelData, 0) }
                    GradientStop { position: 0.2; color: wave.modelData }
                    GradientStop { position: 0.8; color: wave.modelData }
                    GradientStop { position: 1; color: Theme.alpha(wave.modelData, 0) }
                }
                PathPolyline {
                    path: {
                        const t = root.scene.time * (0.9 - wave.index * 0.2) + wave.index * 2, size = 3 + 13 * root.scene.audio, points = [];
                        for (let i = 0; i <= 70; i++) {
                            const p = i / 70;
                            points.push(Qt.point(60 + p * (wave.width - 120), size * Math.sin(p * Math.PI) * (0.65 * Math.sin(p * 21 + t) + 0.35 * Math.sin(p * 47 - t * 1.7))));
                        }
                        return [...points, ...points.map(q => Qt.point(q.x, q.y + 1.8)).reverse(), points[0]];
                    }
                }
            }
        }
    }
}
