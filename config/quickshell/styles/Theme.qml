pragma Singleton
// Design tokens: every colour, font, radius and duration comes from here.
// Colours and radii belong to the theme (themes/<id>.json); these are the defaults.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root
    readonly property string current: store.id

    // Named after the default theme: pink is the main accent, red the second and
    // the alert colour, purple the third.
    property color background: store.colors.background ?? "#09090D"
    property color surface: store.colors.surface ?? "#14141B"
    property color surfaceAlt: store.colors.surfaceAlt ?? "#1D1B27"
    property color hover: store.colors.hover ?? "#2B2839"
    property color red: store.colors.secondary ?? "#FF3158"
    property color pink: store.colors.primary ?? "#FF3CAC"
    property color purple: store.colors.tertiary ?? "#9B5CFF"
    property color text: store.colors.text ?? "#F2F0F7"
    property color muted: store.colors.muted ?? "#858292"

    // Written by porsche-theme; a change here restyles the running shell.
    FileView {
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/porsche-rice/theme/current.json"
        blockLoading: true
        watchChanges: true
        printErrors: false   // absent until a theme is chosen
        onFileChanged: reload()
        JsonAdapter {
            id: store
            property string id: "porsche"
            property var colors: ({})
            property var style: ({})
        }
    }

    // Without compositor blur, panels need to be more opaque to stay readable.
    readonly property color panel: alpha(background, Config.lite ? 0.90 : 0.68)
    readonly property color card: alpha(surfaceAlt, Config.lite ? 0.80 : 0.62)
    readonly property color cardHover: alpha(hover, 0.90)
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.08)
    readonly property color track: Qt.rgba(1, 1, 1, 0.09)

    readonly property string ui: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    readonly property int radiusLarge: store.style.radiusLarge ?? 24
    readonly property int radius: store.style.radius ?? 16
    readonly property int radiusSmall: store.style.radiusSmall ?? 10
    readonly property int gap: 12

    readonly property int fast: Config.reducedMotion ? 0 : 140
    readonly property int normal: Config.reducedMotion ? 0 : 260
    readonly property int slow: Config.reducedMotion ? 0 : 480

    // How things arrive: a hologram settles in place, a racer comes in fast from the side.
    readonly property bool holographic: current === "night-harbor"
    readonly property int enter: holographic ? Easing.OutQuint : Easing.OutExpo

    function alpha(c: color, a: real): color {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
