pragma Singleton
// Laptop backlight through brightnessctl. Without one, components/Dimmer.qml darkens the
// picture instead. The kernel's own file is watched, for changes made by other programs.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool available: false   // there is a backlight
    property bool software: false    // there is none
    property real value: 1   // 0..1
    property real pending: -1
    property string device: ""
    property int maximum: 1
    signal changed()         // by something other than the slider

    function parse(line: string): void {
        // device,class,current,percent%,max
        const f = line.trim().split(",");
        available = f.length >= 5 && f[1] === "backlight";
        software = !available;
        if (software) return;
        if (!set.running) value = Number(f[2]) / Number(f[4]);
        maximum = Number(f[4]);
        device = f[0];
    }
    function step(by: real): void { apply(value + by); changed(); }   // from the keys
    function apply(v: real): void {
        if (software) { value = Math.max(0.2, Math.min(1, v)); return; }   // never black
        value = Math.max(0.02, Math.min(1, v));
        pending = value;
        if (!set.running) flush();
    }
    function flush(): void {
        if (pending < 0) return;
        set.command = ["brightnessctl", "-q", "-c", "backlight", "set", Math.round(pending * 100) + "%"];
        pending = -1;
        set.running = true;
    }
    function refresh(): void { get.running = true; }

    // `command -v` keeps this quiet when brightnessctl is not installed.
    Process {
        id: get
        running: true
        command: ["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -m -c backlight 2>/dev/null | head -1"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Process { id: set; onExited: root.flush() }
    FileView {
        path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const now = Number(text()) / root.maximum;
            // apply() rounds to whole percents; anything further off came from elsewhere.
            if (set.running || root.pending >= 0 || Math.abs(now - root.value) < 0.006) return;
            root.value = now;
            root.changed();
        }
    }
}
