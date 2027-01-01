// Darkens the picture on screens without a backlight to turn down.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.styles
import qs.services

PanelWindow {
    id: root
    property real shade: Brightness.software ? 1 - Brightness.value : 0
    Behavior on shade { NumberAnimation { duration: Theme.fast } }
    visible: shade > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Qt.rgba(0, 0, 0, shade)
    mask: Region {}   // clicks go through
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-dimmer"
}
