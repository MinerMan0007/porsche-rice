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

    // --- Behaviour --------------------------------------------------------
    readonly property string terminal: "kitty"
    readonly property int workspaceCount: 8
    readonly property bool showWidgets: true
    readonly property int popupTimeout: 6000       // ms, used when the app gives none
    readonly property int nightTemperature: 4200   // Kelvin

    // --- Weather ----------------------------------------------------------
    // Off until coordinates are set, so nothing is sent anywhere by default.
    // Example for Tallinn: 59.437, 24.754. Data comes from open-meteo.com.
    readonly property string weatherName: ""
    readonly property real weatherLatitude: NaN
    readonly property real weatherLongitude: NaN

    Process {
        running: root.profile === "auto"
        command: ["sh", "-c", "ls /dev/dri/renderD* >/dev/null 2>&1"]
        onExited: code => root.hasGpu = code === 0
    }
}
