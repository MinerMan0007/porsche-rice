// A window of its own, so its animation does not redraw the whole desktop layer.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs

PanelWindow {
    id: root
    readonly property real factor: Math.min(screen.width / 1920, screen.height / 1000)   // as in DesktopWidgets
    readonly property var workspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null

    anchors.bottom: true
    margins.bottom: 28 * factor
    implicitWidth: Math.ceil(visual.implicitWidth * factor)
    implicitHeight: Math.ceil(visual.implicitHeight * factor)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}   // clicks go through
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "porsche-visual"

    ThemeVisual {
        id: visual
        width: implicitWidth
        height: implicitHeight
        scale: root.factor
        transformOrigin: Item.TopLeft
        // Rest while covered: by a fullscreen window, or without a GPU by any window.
        running: !(Config.lite ? (root.workspace?.toplevels.values.length ?? 0) > 0 : root.workspace?.hasFullscreen ?? false)
    }
}
