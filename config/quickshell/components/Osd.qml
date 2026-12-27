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
    visible: shown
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
        anchors.fill: parent
        radius: height / 2
        NeonSlider { anchors { fill: parent; margins: 8; rightMargin: 18 } icon: Audio.icon; value: Audio.volume; dimmed: Audio.muted }
    }
}
