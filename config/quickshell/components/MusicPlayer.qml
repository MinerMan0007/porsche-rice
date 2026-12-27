// MPRIS player card with album art, seek bar and transport controls.
import QtQuick
import Quickshell.Widgets
import qs.styles
import qs.services

Card {
    id: root
    readonly property var player: Players.active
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
            source: root.player?.trackArtUrl ?? ""
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize { width: 272; height: 272 }
        }
    }
    Column {
        anchors { left: art.right; leftMargin: 18; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
        spacing: 4
        Label { width: parent.width; text: root.player ? (root.player.trackTitle || root.player.identity) : "Nothing playing"; font.pixelSize: 17; font.weight: Font.DemiBold }
        Label { width: parent.width; text: root.player ? root.player.trackArtist : "Start a player to control it here"; color: Theme.muted }
        Item { width: 1; height: 4 }
        Row {
            x: -8
            spacing: 6
            IconButton { size: 38; iconSize: 22; icon: Icons.previous; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            IconButton { size: 38; iconSize: 22; icon: root.player?.isPlaying ? Icons.pause : Icons.play; active: root.player !== null; enabled: root.player?.canTogglePlaying ?? false; onClicked: root.player.togglePlaying() }
            IconButton { size: 38; iconSize: 22; icon: Icons.next; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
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
