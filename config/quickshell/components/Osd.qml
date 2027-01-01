// Brief popup near the bottom: volume and brightness when they change outside the
// control centre, and the song when a new one starts.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.styles
import qs.services

PanelWindow {
    id: root
    property bool shown: false
    property string kind: "volume"   // or "brightness", "song"
    property bool armed: false   // ignore the initial value at startup
    screen: Ui.screen
    property real progress: shown ? 1 : 0
    Behavior on progress { NumberAnimation { duration: root.shown ? Theme.normal : Theme.fast; easing.type: Easing.OutCubic } }
    visible: progress > 0
    anchors.bottom: true
    margins.bottom: 90
    implicitWidth: 340; implicitHeight: 76   // the largest card
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-osd"

    function show(what: string): void {
        if (!armed || (what !== "song" && Ui.panel === "control")) return;
        kind = what;
        shown = true;
        hide.interval = what === "song" ? 3200 : 1400;
        hide.restart();
    }
    Timer { interval: 3000; running: true; onTriggered: root.armed = true }
    Timer { id: hide; onTriggered: root.shown = false }
    Connections {
        target: Audio
        function onVolumeChanged(): void { root.show("volume"); }
        function onMutedChanged(): void { root.show("volume"); }
    }
    Connections { target: Brightness; function onChanged(): void { root.show("brightness"); } }

    // --- Song ---
    readonly property var player: Players.active
    readonly property string song: player?.trackTitle ? player.trackTitle + "\n" + player.trackArtist : ""
    property string announced: ""
    property var card: ({ title: "", artist: "", art: "" })   // stays as it was while fading out
    onSongChanged: settle.restart()
    Timer {   // title, artist and cover arrive one after another
        id: settle
        interval: 350
        onTriggered: {
            if (!root.song || root.song === root.announced) return;
            // Do not push the volume or the brightness away; come back after it.
            if (root.shown && root.kind !== "song") { restart(); return; }
            root.announced = root.song;
            if (!root.player.isPlaying) return;
            root.card = { title: root.player.trackTitle, artist: root.player.trackArtist, art: root.player.trackArtUrl };
            root.show("song");
        }
    }

    Card {
        visible: root.kind !== "song"
        width: 300; height: 54
        x: (parent.width - width) / 2
        y: parent.height - height + (1 - root.progress) * 14
        opacity: root.progress
        radius: height / 2
        NeonSlider {
            readonly property bool light: root.kind === "brightness"
            anchors { fill: parent; margins: 8; rightMargin: 18 }
            icon: light ? Icons.brightness : Audio.icon
            value: light ? Brightness.value : Audio.volume
            dimmed: !light && Audio.muted
        }
    }
    Card {
        visible: root.kind === "song"
        width: parent.width; height: parent.height
        y: (1 - root.progress) * 14
        opacity: root.progress
        ClippingRectangle {
            id: cover
            x: 12; anchors.verticalCenter: parent.verticalCenter
            width: 52; height: 52
            radius: Theme.radiusSmall
            color: Theme.surfaceAlt
            Glyph { anchors.centerIn: parent; text: Icons.music; font.pixelSize: 22; color: Theme.purple }
            Image {
                anchors.fill: parent
                source: root.card.art
                visible: status === Image.Ready
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize { width: 104; height: 104 }
            }
        }
        Column {
            anchors { left: cover.right; leftMargin: 14; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            spacing: 3
            Label { width: parent.width; text: root.card.title; font.pixelSize: 15; font.weight: Font.DemiBold }
            Label { width: parent.width; visible: text !== ""; text: root.card.artist; color: Theme.muted }
        }
    }
}
