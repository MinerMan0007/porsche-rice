pragma Singleton
// The themes on disk. bin/porsche-theme does the switching.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.styles

Singleton {
    id: root
    property var list: []
    readonly property string tool: Quickshell.env("HOME") + "/.local/bin/porsche-theme"

    function refresh(): void { lister.running = true; }
    // Ignored while a switch is still going on.
    function apply(id: string): void {
        if (id !== Theme.current && !setter.running) setter.exec([tool, "set", id]);
    }

    Process {
        id: lister
        running: true
        command: [root.tool, "list"]
        stdout: StdioCollector {
            onStreamFinished: { try { root.list = JSON.parse(text); } catch (e) { console.warn("themes: could not read the list"); } }
        }
    }
    Process { id: setter }
}
