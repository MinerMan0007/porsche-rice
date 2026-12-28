// Round instrument, after the five-dial cluster of the classic 911.
import QtQuick
import QtQuick.Shapes
import qs
import qs.styles

Item {
    id: root
    property real value: 0             // 0..1
    property string label
    property string reading
    property string unit
    property int ticks: 20
    property int majorEvery: 5
    property var numerals: []          // drawn evenly along the scale
    property real redline: 0.85
    property bool clock: false         // analogue clock instead of a gauge
    property date time
    property real size: 180
    readonly property real sweep: 270
    readonly property real start: 135  // degrees, clockwise from 3 o'clock

    implicitWidth: size
    implicitHeight: size

    // Bezel and face
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.alpha(Theme.background, Config.lite ? 0.92 : 0.80)
        border.width: Math.max(2, root.size * 0.014)
        border.color: Qt.lighter(Theme.cardHover, 1.3)
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: root.size * 0.022
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.pink, 0.28)
    }

    // Scale
    Repeater {
        model: root.clock ? 12 : root.ticks + 1
        Item {
            required property int index
            readonly property bool major: root.clock ? index % 3 === 0 : index % root.majorEvery === 0
            anchors.fill: parent
            rotation: root.clock ? index * 30 : root.start + 90 + root.sweep * index / root.ticks
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.size * 0.055
                width: parent.major ? 2.5 : 1.5
                height: root.size * (parent.major ? 0.065 : 0.035)
                radius: 1
                antialiasing: true
                color: !root.clock && parent.index / root.ticks >= root.redline ? Theme.red : parent.major ? Theme.text : Theme.muted
            }
        }
    }
    Repeater {
        model: root.numerals
        Label {
            required property int index
            required property var modelData
            readonly property real angle: (root.start + root.sweep * index / (root.numerals.length - 1)) * Math.PI / 180
            x: root.size / 2 + Math.cos(angle) * root.size * 0.325 - width / 2
            y: root.size / 2 + Math.sin(angle) * root.size * 0.325 - height / 2
            text: modelData
            font.pixelSize: root.size * 0.06
            font.weight: Font.DemiBold
        }
    }

    // Value arc
    Shape {
        visible: !root.clock
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: root.size * 0.02
            strokeColor: gauge.shown >= root.redline ? Theme.red : Theme.pink
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.size * 0.468; radiusY: radiusX
                startAngle: root.start
                sweepAngle: Math.max(0.5, root.sweep * gauge.shown)
            }
        }
    }

    // Needle; `shown` eases towards the value like a real pointer.
    Item {
        id: gauge
        property real shown: Math.max(0, Math.min(1, root.value))
        visible: !root.clock
        anchors.fill: parent
        rotation: root.start + 90 + root.sweep * shown
        Behavior on shown { NumberAnimation { duration: Config.lite ? 350 : 700; easing.type: Easing.OutCubic } }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.size * 0.10
            width: Math.max(2, root.size * 0.014)
            height: root.size * 0.46
            radius: width / 2
            antialiasing: true
            color: Theme.red
        }
    }

    // Clock hands
    Repeater {
        model: root.clock ? [{ a: (root.time.getHours() % 12 + root.time.getMinutes() / 60) * 30, l: 0.25, w: 0.026 },
                             { a: root.time.getMinutes() * 6, l: 0.37, w: 0.018 }] : []
        Item {
            required property var modelData
            anchors.fill: parent
            rotation: modelData.a
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.size * (0.5 - parent.modelData.l)
                width: root.size * parent.modelData.w
                height: root.size * parent.modelData.l
                radius: width / 2
                antialiasing: true
                color: Theme.text
            }
        }
    }

    // Hub
    Rectangle {
        anchors.centerIn: parent
        width: root.size * 0.11; height: width; radius: width / 2
        color: Theme.surfaceAlt
        border.width: 1
        border.color: Qt.lighter(Theme.cardHover, 1.65)
    }

    // Reading
    Column {
        visible: !root.clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.size * 0.655
        spacing: 0
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 2
            Label { id: big; mono: true; text: root.reading; font.pixelSize: root.size * 0.115; font.weight: Font.Bold }
            Label { mono: true; text: root.unit; font.pixelSize: root.size * 0.06; color: Theme.muted; anchors.baseline: big.baseline }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.label; font.pixelSize: Math.max(10, root.size * 0.055); font.letterSpacing: 1; color: Theme.muted }
    }
}
