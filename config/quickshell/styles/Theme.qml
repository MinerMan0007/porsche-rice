pragma Singleton
// Design tokens: every colour, font, radius and duration comes from here.
import QtQuick
import Quickshell
import qs

Singleton {
    readonly property color background: "#09090D"
    readonly property color surface: "#14141B"
    readonly property color surfaceAlt: "#1D1B27"
    readonly property color red: "#FF3158"
    readonly property color pink: "#FF3CAC"
    readonly property color purple: "#9B5CFF"
    readonly property color text: "#F2F0F7"
    readonly property color muted: "#858292"

    // Without compositor blur, panels need to be more opaque to stay readable.
    readonly property color panel: alpha(background, Config.lite ? 0.90 : 0.68)
    readonly property color card: alpha(surfaceAlt, Config.lite ? 0.80 : 0.62)
    readonly property color cardHover: alpha("#2B2839", 0.90)
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.08)
    readonly property color track: Qt.rgba(1, 1, 1, 0.09)

    readonly property string ui: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    readonly property int radiusLarge: 24
    readonly property int radius: 16
    readonly property int radiusSmall: 10
    readonly property int gap: 12

    readonly property int fast: 140
    readonly property int normal: 260
    readonly property int slow: 480

    function alpha(c: color, a: real): color {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
