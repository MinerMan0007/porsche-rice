// Night Harbor: the skyline of NeonCity.qml. Every key lights more floors, from the
// middle towers outwards; a wrong password turns the lights off.
import QtQuick
import "."

Item {
    id: root
    property real level: 0      // 0..1
    property bool failed: false
    readonly property real water: 190

    property real power: level
    Behavior on power { NumberAnimation { duration: root.failed ? Look.slow : Look.normal; easing.type: Easing.OutCubic } }

    function noise(n: real): real { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); }
    function edge(x: real): real { return Math.max(0, Math.min(1, Math.min(x, width - x) / 150)); }   // fades both ends

    Canvas {   // haze and buildings, painted once
        anchors.fill: parent
        onPaint: {
            const g = getContext("2d");
            g.reset();
            g.save();
            g.translate(width / 2, 150);
            g.scale(width / 2, 112);
            const haze = g.createRadialGradient(0, 0, 0, 0, 0, 1);
            haze.addColorStop(0, Look.alpha(Look.background, 0.88));
            haze.addColorStop(0.6, Look.alpha(Look.background, 0.62));
            haze.addColorStop(1, Look.alpha(Look.background, 0));
            g.fillStyle = haze;
            g.fillRect(-1, -1, 2, 2);
            g.restore();
            for (let x = 58, i = 0; x < width - 90; i++) {
                const w = 24 + 24 * root.noise(i + 7), a = root.edge(x + w / 2);
                const h = Math.round((22 + 62 * root.noise(i + 90)) * (0.5 + 0.5 * a));
                const top = root.water - h;
                g.fillStyle = Look.alpha(Look.background, 0.85 * a);
                g.fillRect(x, top, w, h);
                g.strokeStyle = Look.alpha(i % 4 === 2 ? Look.secondary : Look.primary, 0.55 * a);
                g.lineWidth = 1;
                g.beginPath();
                g.moveTo(x + 0.5, root.water); g.lineTo(x + 0.5, top + 0.5); g.lineTo(x + w - 0.5, top + 0.5); g.lineTo(x + w - 0.5, root.water);
                if (i % 3 === 0) { g.moveTo(x + w / 2, top); g.lineTo(x + w / 2, top - 13); }
                g.stroke();
                for (let wy = top + 6, k = 0; wy < root.water - 5; wy += 7)
                    for (let wx = x + 5; wx < x + w - 5; wx += 6, k++) {
                        const n = root.noise(i * 31 + k);
                        if (n < 0.42) continue;
                        g.fillStyle = Look.alpha(n > 0.93 ? Look.secondary : Look.primary, (0.2 + 0.5 * root.noise(k + i)) * a);
                        g.fillRect(wx, wy, 3, 2.5);
                    }
                x += w + 6;
            }
        }
    }

    component Tower: Item {
        id: tower
        property int place          // 0 in the middle, lit first; 2 at the ends
        property int floors: 10
        readonly property color tone: root.failed ? Look.secondary : place === 1 ? Look.primary : Look.tertiary
        readonly property real share: Math.max(0, Math.min(1, root.power * 3 - place))
        readonly property int lit: Math.round(share * floors)
        readonly property real rise: floors * 7 + 6
        width: 52
        y: root.water - rise
        height: rise

        Rectangle {
            anchors.fill: parent
            color: Look.alpha(Look.background, 0.94)
            border.width: 1.5
            border.color: Look.alpha(tower.tone, 0.9)
            Behavior on border.color { ColorAnimation { duration: Look.fast } }
        }
        Repeater {
            model: tower.floors
            Rectangle {
                required property int index
                x: 6; y: tower.rise - 8 - index * 7
                width: tower.width - 12; height: 4
                color: index < tower.lit ? tower.tone : Look.alpha(tower.tone, 0.13)
                Behavior on color { ColorAnimation { duration: Look.fast } }
            }
        }
        Rectangle {   // reflection
            y: tower.rise; width: parent.width; height: 48
            gradient: Gradient {
                GradientStop { position: 0; color: Look.alpha(tower.tone, 0.10 + 0.34 * tower.share) }
                GradientStop { position: 1; color: Look.alpha(tower.tone, 0) }
            }
        }
    }
    Tower { x: 304; width: 60; floors: 11; place: 0 }
    Tower { x: 566; width: 60; floors: 11; place: 0 }
    Tower { x: 226; floors: 13; place: 1 }
    Tower { x: 652; floors: 13; place: 1 }
    Tower { x: 150; place: 2 }
    Tower { x: 728; place: 2 }

    Rectangle {   // shoreline
        y: root.water; width: parent.width; height: 1.5
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Look.alpha(Look.primary, 0) }
            GradientStop { position: 0.5; color: root.failed ? Look.secondary : Look.primary }
            GradientStop { position: 1; color: Look.alpha(Look.primary, 0) }
        }
    }
}
