pragma Singleton
// Which panel is open, and on which screen. Only one panel at a time.
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root
    property string panel: ""   // "", "launcher", "control", "notifications", "calendar", "weather", "screenshot", "keybinds"
    property ShellScreen screen: Quickshell.screens[0] ?? null

    function toggle(name: string): void {
        if (panel === name) { panel = ""; return; }
        const focused = Hyprland.focusedMonitor?.name;
        screen = Quickshell.screens.find(s => s.name === focused) ?? Quickshell.screens[0] ?? null;
        panel = name;
    }
    function close(): void { panel = ""; }
}
