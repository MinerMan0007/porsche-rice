pragma Singleton
// Design tokens, as in styles/Theme.qml of the shell. `config` is data/theme.conf,
// written by `porsche-login sync`; without it the colours of the default theme are used.
import QtQuick

QtObject {
    readonly property color background: config.background ?? "#09090D"
    readonly property color surface: config.surface ?? "#14141B"
    readonly property color hover: config.hover ?? "#2B2839"
    readonly property color primary: config.primary ?? "#FF3CAC"
    readonly property color secondary: config.secondary ?? "#FF3158"
    readonly property color tertiary: config.tertiary ?? "#9B5CFF"
    readonly property color text: config.text ?? "#F2F0F7"
    readonly property color muted: config.muted ?? "#858292"
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.08)
    readonly property int radius: Number(config.radius ?? 16)
    readonly property int radiusSmall: Number(config.radiusSmall ?? 10)

    readonly property bool holographic: config.id === "night-harbor"
    readonly property bool preview: config.preview === "true"   // no daemon to ask what the computer can do

    readonly property string ui: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    readonly property bool still: config.motion === "reduced"
    readonly property int fast: still ? 0 : 140
    readonly property int normal: still ? 0 : 260
    readonly property int slow: still ? 0 : 480

    // The widgets of the desktop are laid out on a 1920-wide canvas; `factor` is the same
    // here, so the clock and the panel do not move. Controls stop shrinking at a size
    // that can still be read and clicked.
    property real factor: 1
    readonly property real size: Math.max(factor, 0.85)

    function alpha(c: color, a: real): color { return Qt.rgba(c.r, c.g, c.b, a); }
}
