pragma Singleton
// Laptop backlight through brightnessctl. Hidden when there is no backlight.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool available: false
    property real value: 0   // 0..1
    property real pending: -1

    function parse(line: string): void {
        // device,class,current,percent%,max
        const f = line.trim().split(",");
        available = f.length >= 5 && f[1] === "backlight";
        if (available && !set.running) value = Number(f[2]) / Number(f[4]);
    }
    function apply(v: real): void {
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
}
