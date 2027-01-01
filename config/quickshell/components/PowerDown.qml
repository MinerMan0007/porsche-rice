// The farewell before a restart or shutdown: the five red lights of a race start
// for the dashboard themes, a city going dark tower by tower for Night Harbor.
// Escape cancels. services/Power.qml runs the command.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.styles
import qs.services

PanelWindow {
    id: root
    property real p: 0   // progress, 0..1
    NumberAnimation on p { to: 1; duration: Power.duration }

    function ramp(from: real, to: real): real { const v = Math.max(0, Math.min(1, (p - from) / (to - from))); return v * v * (3 - 2 * v); }
    function noise(n: real): real { const v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return v - Math.floor(v); }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-power"
    WlrLayershell.keyboardFocus: !Power.sent && screen === Ui.screen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Item { focus: true; Keys.onEscapePressed: Power.cancel() }

    Rectangle { anchors.fill: parent; color: Theme.background; opacity: root.ramp(0, 0.12) }
    Loader {
        anchors.fill: parent
        opacity: root.ramp(0.02, 0.14)
        sourceComponent: Theme.current === "night-harbor" ? city : lights
    }
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.16 }
        spacing: 8
        opacity: root.ramp(0.02, 0.14) * (1 - root.ramp(0.86, 0.97))
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Power.action === "Restart" ? "Restarting" : "Shutting down"; font { pixelSize: 24; weight: Font.Bold; italic: !Theme.holographic; letterSpacing: 2 } }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Esc to cancel"; color: Theme.muted }
    }

    Component {
        id: lights
        Item {
            id: gantry
            readonly property real lamp: Math.min(width * 0.085, height * 0.16)
            readonly property bool out: root.p >= 0.84   // all five at once
            Rectangle {
                anchors.centerIn: row
                width: row.width + gantry.lamp * 0.7; height: gantry.lamp * 1.5
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1; border.color: Theme.hairline
            }
            Row {
                id: row
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.42 - height / 2
                spacing: gantry.lamp * 0.32
                Repeater {
                    model: 5
                    Rectangle {
                        id: bulb
                        required property int index
                        readonly property bool on: root.p >= 0.16 + 0.125 * index && !gantry.out
                        width: gantry.lamp; height: width; radius: width / 2
                        color: Theme.background
                        border.width: 2; border.color: Theme.alpha(Theme.red, on ? 1 : 0.25)
                        Repeater {   // light around the lamp; left out without a GPU
                            model: Config.lite ? 0 : 3
                            Rectangle {
                                required property int index
                                anchors.centerIn: parent
                                width: bulb.width * (1.1 + 0.12 * index); height: width; radius: width / 2
                                color: Theme.alpha(Theme.red, 0.10)
                                visible: bulb.on
                            }
                        }
                        Rectangle {
                            anchors { fill: parent; margins: 2 }
                            radius: width / 2
                            opacity: bulb.on ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.tint(Theme.red, Theme.alpha(Theme.text, 0.28)) }
                                GradientStop { position: 0.6; color: Theme.red }
                                GradientStop { position: 1; color: Qt.tint(Theme.red, Theme.alpha(Theme.background, 0.35)) }
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: city
        Item {
            id: skyline
            readonly property real water: height * 0.64
            readonly property int towers: Config.lite ? 13 : 19
            Repeater {
                model: skyline.towers
                Item {
                    id: tower
                    required property int index
                    readonly property color tone: index % 4 === 2 ? Theme.red : index % 3 ? Theme.pink : Theme.purple
                    // From both ends towards the middle; the tallest goes last.
                    readonly property real middle: 1 - Math.abs(2 * index / (skyline.towers - 1) - 1)
                    readonly property real end: 0.2 + 0.56 * middle + 0.04 * (index % 2)
                    readonly property real power: 1 - root.ramp(end, end + 0.06)
                    width: skyline.width * 0.8 / skyline.towers - 10
                    height: skyline.height * (0.10 + 0.14 * root.noise(index) + 0.22 * middle)
                    x: skyline.width * 0.1 + index * (width + 10) + 5
                    y: skyline.water - height
                    Rectangle { anchors.fill: parent; color: Theme.surface; border.width: 1.5; border.color: Theme.alpha(tower.tone, 0.12 + 0.75 * tower.power) }
                    Canvas {   // windows, painted once
                        anchors { fill: parent; margins: 8 }
                        opacity: tower.power
                        onPaint: {
                            const g = getContext("2d");
                            g.reset();
                            for (let y = 0, k = 0; y < height - 5; y += 13)
                                for (let x = 0; x < width - 6; x += 12, k++) {
                                    const n = root.noise(tower.index * 31 + k);
                                    if (n < 0.35) continue;
                                    g.fillStyle = Theme.alpha(tower.tone, 0.35 + 0.65 * n);
                                    g.fillRect(x, y, 6, 5);
                                }
                        }
                    }
                    Rectangle {   // reflection
                        y: tower.height; width: parent.width; height: skyline.height * 0.09
                        opacity: tower.power
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.alpha(tower.tone, 0.3) }
                            GradientStop { position: 1; color: Theme.alpha(tower.tone, 0) }
                        }
                    }
                }
            }
            Rectangle {
                y: skyline.water; width: parent.width; height: 1.5
                opacity: 1 - root.ramp(0.84, 0.94)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.alpha(Theme.pink, 0) }
                    GradientStop { position: 0.5; color: Theme.pink }
                    GradientStop { position: 1; color: Theme.alpha(Theme.pink, 0) }
                }
            }
        }
    }
}
