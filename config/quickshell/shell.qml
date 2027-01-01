//@ pragma UseQApplication
// Entry point: creates per-screen surfaces, shared panels and shortcuts.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs
import qs.components
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property ShellScreen modelData
            TopBar { screen: perScreen.modelData }
            LazyLoader { active: Config.showWidgets; DesktopWidgets { screen: perScreen.modelData } }
            LazyLoader { active: Config.showWidgets; ThemeVisualWindow { screen: perScreen.modelData } }
            ThemeTransition { screen: perScreen.modelData }
            Dimmer { screen: perScreen.modelData }
            LazyLoader { active: Power.action !== ""; PowerDown { screen: perScreen.modelData } }
        }
    }

    Launcher {}
    ControlCenter {}
    NotificationCenter {}
    CalendarPopup {}
    WeatherPopup {}
    ScreenshotPopup {}
    Keybinds {}
    NotificationPopups {}
    Osd {}

    // Bound in hypr/porsche/binds.lua through hl.dsp.global("quickshell:<name>").
    GlobalShortcut { name: "launcher"; description: "Toggle the launcher"; onPressed: Ui.toggle("launcher") }
    GlobalShortcut { name: "control"; description: "Toggle the control center"; onPressed: Ui.toggle("control") }
    GlobalShortcut { name: "notifications"; description: "Toggle notifications"; onPressed: Ui.toggle("notifications") }

    // Scripting: qs ipc call shell toggle launcher
    IpcHandler {
        target: "shell"
        function toggle(panel: string): void { Ui.toggle(panel); }
        function close(): void { Ui.close(); }
        function brighter(): void { Brightness.step(0.05); }
        function dimmer(): void { Brightness.step(-0.05); }
    }
}
