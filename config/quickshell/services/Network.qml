pragma Singleton
// Connection state from NetworkManager, throughput from /proc/net/dev.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.styles

Singleton {
    id: root
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var wifiNetwork: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property bool connected: wired !== null || wifiNetwork !== null
    readonly property string device: wired?.name ?? (wifiNetwork ? wifi.name : "")
    readonly property string label: wired ? "Ethernet" : wifiNetwork ? wifiNetwork.name : "Offline"
    readonly property string icon: wired ? Icons.ethernet : wifiNetwork ? Icons.wifi : Icons.wifiOff

    property real down: 0   // bytes per second
    property real up: 0
    property var history: new Array(40).fill(0)
    property var last: null

    function toggleWifi(): void { if (wifi) Networking.wifiEnabled = !Networking.wifiEnabled; }

    function rate(b: real): string {
        if (b >= 1048576) return (b / 1048576).toFixed(1) + " MB/s";
        return (b / 1024).toFixed(b < 10240 ? 1 : 0) + " KB/s";
    }

    function sample(text: string): void {
        const line = text.split("\n").find(l => l.trim().startsWith(root.device + ":"));
        if (!root.device || !line) { down = 0; up = 0; last = null; return; }
        const f = line.slice(line.indexOf(":") + 1).trim().split(/\s+/).map(Number);
        const now = Date.now();
        if (last && last.device === root.device && now > last.time) {
            const dt = (now - last.time) / 1000;
            down = Math.max(0, (f[0] - last.rx) / dt);
            up = Math.max(0, (f[8] - last.tx) / dt);
            history = history.slice(1).concat(down + up);
        }
        last = { device: root.device, rx: f[0], tx: f[8], time: now };
    }

    FileView { id: dev; path: "/proc/net/dev"; onLoaded: root.sample(text()) }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: dev.reload() }
}
