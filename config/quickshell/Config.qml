pragma Singleton
// User-editable settings. Everything you are likely to change lives here.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // --- Performance ------------------------------------------------------
    // "auto" picks "lite" when there is no GPU render node (e.g. in a VM).
    // Force one with "lite" or "full".
    readonly property string profile: "auto"
    property bool hasGpu: true
    readonly property bool lite: profile === "lite" || (profile === "auto" && !hasGpu)

    // --- Motion -----------------------------------------------------------
    // "auto" follows the desktop-wide setting (org.gnome.desktop.interface
    // enable-animations), read at start. Force one with "full" or "reduced".
    readonly property string motion: "auto"
    property bool systemMotion: true
    readonly property bool reducedMotion: motion === "reduced" || (motion === "auto" && !systemMotion)

    // --- Behaviour --------------------------------------------------------
    readonly property string terminal: "kitty"
    readonly property int workspaceCount: 8
    readonly property bool showWidgets: true
    readonly property int popupTimeout: 6000       // ms, used when the app gives none
    readonly property int nightTemperature: 4200   // Kelvin

    // --- Weather ----------------------------------------------------------
    // The cities offered at first; add or remove others in the weather popup.
    // Data comes from open-meteo.com. An empty list turns weather off.
    readonly property var weatherCities: [
        { name: "Tallinn", country: "Estonia", latitude: 59.437, longitude: 24.754 },
        { name: "Tartu", country: "Estonia", latitude: 58.378, longitude: 26.729 }
    ]

    Process {
        running: root.motion === "auto"
        command: ["sh", "-c", "gsettings get org.gnome.desktop.interface enable-animations 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: root.systemMotion = text.trim() !== "false" }
    }
    Process {
        running: root.profile === "auto"
        command: ["sh", "-c", "ls /dev/dri/renderD* >/dev/null 2>&1"]
        onExited: code => root.hasGpu = code === 0
    }
}
