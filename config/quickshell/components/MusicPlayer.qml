// MPRIS player card with album art, seek bar and transport controls.
import QtQuick
import Quickshell.Widgets
import qs
import qs.styles
import qs.services

Card {
    id: root
    lively: true
    readonly property var player: Players.active
    readonly property string title: player ? (player.trackTitle || player.identity) : "Nothing playing"
    readonly property string artist: player ? player.trackArtist : "Start a player to control it here"
    readonly property string artUrl: player?.trackArtUrl ?? ""
    // What is on screen. It follows the player after a short fade-out.
    property string shownTitle: title
    property string shownArtist: artist
    property string shownArt: artUrl
    onTitleChanged: textSwap.restart()
    onArtistChanged: textSwap.restart()
    onArtUrlChanged: artSwap.restart()
    Timer { id: textSwap; interval: Theme.normal; onTriggered: { root.shownTitle = root.title; root.shownArtist = root.artist; } }
    Timer { id: artSwap; interval: Theme.normal; onTriggered: root.shownArt = root.artUrl }

    opacity: 0
    Component.onCompleted: opacity = 1
    Behavior on opacity { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }

    implicitWidth: 430
    implicitHeight: 168

    ClippingRectangle {
        id: art
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        width: 136; height: 136
        radius: Theme.radius
        color: Theme.surfaceAlt
        Glyph { anchors.centerIn: parent; text: Icons.music; font.pixelSize: 44; color: Theme.alpha(Theme.purple, 0.7) }
        Image {
            anchors.fill: parent
            source: root.shownArt
            opacity: status === Image.Ready && !artSwap.running ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.normal } }
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize { width: 272; height: 272 }
        }
    }
    Column {
        anchors { left: art.right; leftMargin: 18; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
        spacing: 4
        Column {
            width: parent.width
            spacing: 4
            opacity: textSwap.running ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.normal } }
            Item {
                width: parent.width
                height: titleLabel.height
                Label { id: titleLabel; width: parent.width - (note.visible ? 24 : 0); text: root.shownTitle; font.pixelSize: 17; font.weight: Font.DemiBold }
                Glyph {
                    id: note
                    property bool up: false
                    visible: root.player?.isPlaying ?? false
                    anchors.right: parent.right
                    y: (parent.height - height) / 2 + (up ? -1.5 : 1.5)
                    text: Icons.music
                    color: up ? Theme.pink : Theme.purple
                    // Without a GPU it steps instead of gliding, which costs two frames per beat, not sixty.
                    Behavior on y { enabled: !Config.lite; NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
                    Behavior on color { enabled: !Config.lite; ColorAnimation { duration: 700 } }
                    Timer { interval: 700; repeat: true; running: note.visible; onTriggered: note.up = !note.up }
                }
            }
            Label { width: parent.width; text: root.shownArtist; color: Theme.muted }
        }
        Item { width: 1; height: 4 }
        Row {
            x: -8
            spacing: 6
            IconButton { size: 38; iconSize: 22; hoverScale: 1.08; icon: Icons.previous; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            IconButton { size: 38; iconSize: 22; hoverScale: 1.08; icon: root.player?.isPlaying ? Icons.pause : Icons.play; active: root.player !== null; enabled: root.player?.canTogglePlaying ?? false; onClicked: root.player.togglePlaying() }
            IconButton { size: 38; iconSize: 22; hoverScale: 1.08; icon: Icons.next; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
            Visualizer { anchors.verticalCenter: parent.verticalCenter; playing: root.player?.isPlaying ?? false }
        }
        Item {
            width: parent.width
            height: 20
            visible: root.player?.lengthSupported ?? false
            Rectangle {
                id: bar
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - times.width - 10
                height: 4; radius: 2
                color: Theme.track
                Rectangle { height: 4; radius: 2; width: parent.width * Players.progress; color: Theme.pink }
                MouseArea {
                    anchors { fill: parent; margins: -8 }
                    enabled: root.player?.canSeek ?? false
                    cursorShape: Qt.PointingHandCursor
                    onClicked: e => root.player.position = Math.max(0, Math.min(1, (e.x - 8) / bar.width)) * root.player.length
                }
            }
            Label { id: times; mono: true; anchors { right: parent.right; verticalCenter: parent.verticalCenter } font.pixelSize: 11; color: Theme.muted; text: root.player ? Players.time(root.player.position) + " / " + Players.time(root.player.length) : "" }
        }
    }
}
