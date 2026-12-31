// Brief volume indicator, shown when volume changes outside the control centre.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.styles
import qs.services

PanelWindow {
    id: root
    property bool shown: false
    property bool armed: false   // ignore the initial value at startup
    screen: Ui.screen
    property real progress: shown ? 1 : 0
    Behavior on progress { NumberAnimation { duration: root.shown ? Theme.normal : Theme.fast; easing.type: Easing.OutCubic } }
    visible: progress > 0
    anchors.bottom: true
    margins.bottom: 90
    implicitWidth: 300; implicitHeight: 54
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-osd"

    function show(): void {
        if (!armed || Ui.panel === "control") return;
        shown = true;
        hide.restart();
    }
    Timer { interval: 3000; running: true; onTriggered: root.armed = true }
    Timer { id: hide; interval: 1400; onTriggered: root.shown = false }
    Connections {
        target: Audio
        function onVolumeChanged(): void { root.show(); }
        function onMutedChanged(): void { root.show(); }
    }
    Card {
        width: parent.width; height: parent.height
        y: (1 - root.progress) * 14
        opacity: root.progress
        radius: height / 2
        NeonSlider { anchors { fill: parent; margins: 8; rightMargin: 18 } icon: Audio.icon; value: Audio.volume; dimmed: Audio.muted }
    }
}
