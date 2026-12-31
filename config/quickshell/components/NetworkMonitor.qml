// Connection name, live throughput and a short history graph.
import QtQuick
import QtQuick.Shapes
import qs.styles
import qs.services

Card {
    id: root
    lively: true

    // The arrow dips once per reading while data really flows.
    component Arrow: Glyph {
        id: arrow
        property real rate
        property int direction: 1
        property real dip: 0
        transform: Translate { y: arrow.dip * arrow.direction }
        Connections { target: Network; function onHistoryChanged(): void { if (arrow.rate > 20480) nudge.restart(); } }
        SequentialAnimation {
            id: nudge
            NumberAnimation { target: arrow; property: "dip"; to: 3; duration: Theme.fast; easing.type: Easing.OutQuad }
            NumberAnimation { target: arrow; property: "dip"; to: 0; duration: Theme.normal; easing.type: Easing.OutCubic }
        }
    }
    implicitWidth: 430
    implicitHeight: 168

    Row {
        x: 20; y: 18
        spacing: 10
        Glyph { text: Network.icon; font.pixelSize: 19; color: Network.connected ? Theme.purple : Theme.red; anchors.verticalCenter: parent.verticalCenter }
        Label { text: Network.label; font.pixelSize: 17; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
        Label { text: Network.device; mono: true; font.pixelSize: 12; color: Theme.muted; anchors.verticalCenter: parent.verticalCenter }
    }
    Shape {
        id: graph
        x: 20; y: 56
        width: parent.width - 40; height: 58
        preferredRendererType: Shape.CurveRenderer
        // At least 64 KB/s full scale, so idle noise stays flat.
        readonly property real peak: Math.max(65536, ...Network.history)
        readonly property var points: Network.history.map((v, i) => Qt.point(i / (Network.history.length - 1) * width, height - 2 - v / peak * (height - 4)))
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                y1: 0; y2: graph.height
                GradientStop { position: 0; color: Theme.alpha(Theme.pink, 0.38) }
                GradientStop { position: 1; color: Theme.alpha(Theme.purple, 0.02) }
            }
            PathPolyline { path: [Qt.point(0, graph.height), ...graph.points, Qt.point(graph.width, graph.height), Qt.point(0, graph.height)] }
        }
        ShapePath {
            strokeWidth: 2; strokeColor: Theme.pink; fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: graph.points }
        }
    }
    Row {
        x: 20
        anchors { bottom: parent.bottom; bottomMargin: 16 }
        spacing: 6
        Arrow { rate: Network.down; text: Icons.down; color: Theme.pink; font.pixelSize: 15 }
        Label { mono: true; text: Network.rate(Network.down); width: 110 }
        Arrow { rate: Network.up; direction: -1; text: Icons.up; color: Theme.purple; font.pixelSize: 15 }
        Label { mono: true; text: Network.rate(Network.up) }
    }
    Label { anchors { right: parent.right; rightMargin: 20; bottom: parent.bottom; bottomMargin: 16 } mono: true; color: Theme.muted; text: "up " + SystemStats.uptime; font.pixelSize: 12 }
}
