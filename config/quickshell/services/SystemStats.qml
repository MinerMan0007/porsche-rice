pragma Singleton
// CPU, memory, load, uptime (/proc), temperature (hwmon) and disk (df).
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real cpu: 0             // 0..1
    property real memory: 0          // 0..1
    property real memoryUsedGiB: 0
    property real memoryTotalGiB: 0
    property real disk: 0            // 0..1
    property string diskFree: ""
    property real load: 0            // 1-minute average
    property int cores: 1
    property string uptime: ""
    property string sensor: ""       // sysfs path, empty when there is no sensor
    readonly property bool hasTemperature: sensor !== ""
    property real temperature: 0     // Celsius
    property var lastCpu: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const lines = text().split("\n");
            const f = lines[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const idle = f[3] + f[4];
            const total = f.reduce((a, b) => a + b, 0);
            root.cores = lines.filter(l => /^cpu\d/.test(l)).length || 1;
            if (root.lastCpu && total > root.lastCpu.total)
                root.cpu = 1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total);
            root.lastCpu = { idle: idle, total: total };
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const get = k => Number(text().match(new RegExp("^" + k + ":\\s+(\\d+)", "m"))?.[1] ?? 0);
            const total = get("MemTotal");
            const used = total - get("MemAvailable");
            root.memory = total ? used / total : 0;
            root.memoryUsedGiB = used / 1048576;
            root.memoryTotalGiB = total / 1048576;
        }
    }
    FileView { id: avg; path: "/proc/loadavg"; onLoaded: root.load = Number(text().split(" ")[0]) }
    FileView {
        id: up
        path: "/proc/uptime"
        onLoaded: {
            const s = Number(text().split(" ")[0]);
            const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
            root.uptime = (d ? d + "d " : "") + (h ? h + "h " : "") + m + "m";
        }
    }
    FileView {
        id: temp
        path: root.sensor
        printErrors: false
        onLoaded: root.temperature = Number(text()) / 1000
    }

    // Find a CPU sensor once: Intel coretemp, AMD k10temp/zenpower, ARM, ACPI.
    Process {
        running: true
        command: ["sh", "-c", "for n in coretemp k10temp zenpower cpu_thermal acpitz; do for d in /sys/class/hwmon/hwmon*; do [ \"$(cat $d/name 2>/dev/null)\" = $n ] && [ -r $d/temp1_input ] && echo $d/temp1_input && exit; done; done; true"]
        stdout: StdioCollector { onStreamFinished: root.sensor = text.trim() }
    }
    Process {
        id: df
        running: true
        command: ["df", "-B1", "--output=used,avail", Quickshell.env("HOME")]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = (text.trim().split("\n")[1] ?? "").trim().split(/\s+/).map(Number);
                if (f.length < 2 || !(f[0] + f[1] > 0)) return;
                root.disk = f[0] / (f[0] + f[1]);
                root.diskFree = Math.round(f[1] / 1073741824) + "G";
            }
        }
    }

    Timer {
        interval: 2000; running: true; repeat: true
        onTriggered: { stat.reload(); mem.reload(); avg.reload(); if (root.hasTemperature) temp.reload(); }
    }
    Timer { interval: 60000; running: true; repeat: true; onTriggered: { up.reload(); df.running = true; } }
}
