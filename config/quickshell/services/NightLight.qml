pragma Singleton
// Runs hyprsunset while enabled; stopping it restores normal colours.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root
    property bool available: false
    readonly property bool active: sunset.running

    function toggle(): void { if (available) sunset.running = !sunset.running; }

    Process {
        running: true
        command: ["sh", "-c", "command -v hyprsunset"]
        onExited: code => root.available = code === 0
    }
    Process { id: sunset; command: ["hyprsunset", "-t", String(Config.nightTemperature)] }
}
