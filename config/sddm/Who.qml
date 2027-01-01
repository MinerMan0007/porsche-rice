// Who signs in, with a line of status above. With several users the name opens a list;
// without any it is a text field.
import QtQuick
import QtQuick.Shapes
import "."

FocusScope {
    id: root
    property string status
    property bool warning: false
    property var names: []          // what is shown for each user
    property int index: 0
    readonly property bool typed: names.length === 0
    readonly property bool several: names.length > 1
    property alias input: input.text
    signal chosen(int index)
    signal submitted()

    readonly property bool tagged: Look.holographic
    readonly property real most: tagged ? 300 * Look.size : Math.max(430 * Look.factor, 190)
    readonly property real nameSize: tagged ? Math.max(29 * Look.factor, 20) : Math.max(44 * Look.factor, 23)
    readonly property real inset: tagged ? 18 * Look.size : 0

    width: tagged ? Math.max(typed ? 220 * Look.size : 0, 190 * Look.factor, line.width + 2 * inset, caption.implicitWidth + 2 * inset) : Math.max(line.width, caption.width)
    height: column.height + (tagged ? 2 * 9 * Look.factor : 0)
    activeFocusOnTab: several

    Shape {
        visible: root.tagged
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            readonly property real cut: 14 * Look.size
            strokeWidth: 1.2
            strokeColor: Look.alpha(root.warning ? Look.secondary : Look.primary, 0.75)
            fillColor: Look.alpha(Look.background, 0.92)
            PathPolyline { path: { const c = 14 * Look.size, w = root.width, h = root.height; return [Qt.point(0, 0), Qt.point(w - c, 0), Qt.point(w, c), Qt.point(w, h), Qt.point(c, h), Qt.point(0, h - c), Qt.point(0, 0)]; } }
        }
    }
    Rectangle { visible: root.tagged; width: 4 * Look.size; height: root.height * 0.34; color: root.warning ? Look.secondary : Look.primary }

    Column {
        id: column
        x: root.inset
        y: root.tagged ? 9 * Look.factor : 0
        width: root.width - 2 * root.inset
        Label {
            id: caption
            x: root.tagged ? 0 : (column.width - width) / 2
            text: root.status.toUpperCase()
            color: root.warning ? Look.secondary : Look.primary
            font { pixelSize: Math.max(12 * Look.factor, 10); weight: Font.Bold; italic: !root.tagged; letterSpacing: 2.5 * Look.size }
        }
        Row {
            id: line
            x: root.tagged ? 0 : (column.width - width) / 2
            spacing: 6 * Look.size
            Label {
                visible: !root.typed
                text: root.names[root.index] ?? ""
                width: Math.min(implicitWidth, root.most)
                font { pixelSize: root.nameSize; weight: root.tagged ? Font.Bold : Font.Normal; italic: !root.tagged; letterSpacing: root.tagged ? 0 : -0.02 * root.nameSize }
            }
            Glyph {
                visible: root.several
                anchors.verticalCenter: parent.verticalCenter
                text: "\u{F0140}"
                color: root.activeFocus || area.containsMouse ? Look.primary : Look.muted
                font.pixelSize: 20 * Look.size
            }
            TextInput {
                id: input
                visible: root.typed
                width: (root.tagged ? 184 : 260) * Look.size
                focus: root.typed
                activeFocusOnTab: root.typed
                clip: true
                color: Look.text
                selectionColor: Look.alpha(Look.primary, 0.5)
                font { family: Look.ui; pixelSize: root.nameSize * 0.8; italic: !root.tagged; weight: root.tagged ? Font.Bold : Font.Normal }
                horizontalAlignment: root.tagged ? Text.AlignLeft : Text.AlignHCenter
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                onAccepted: root.submitted()
                Label {
                    anchors.fill: parent
                    visible: input.text === ""
                    text: "User name"
                    color: Look.muted
                    font: input.font
                    horizontalAlignment: input.horizontalAlignment
                }
            }
        }
    }
    Rectangle {   // the field, or the keyboard focus
        visible: root.typed || root.several && root.activeFocus
        anchors { bottom: parent.bottom; bottomMargin: root.tagged ? 5 * Look.factor : 0; horizontalCenter: parent.horizontalCenter }
        width: line.width; height: 1.5
        color: Look.alpha(Look.primary, root.activeFocus ? 1 : 0.4)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.several
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.open()
    }
    function open(): void { menu.show(root, names, index, i => root.chosen(i)); }
    Keys.enabled: several
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Up)
            chosen((index + (event.key === Qt.Key_Down ? 1 : names.length - 1)) % names.length);
        else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) open();
        else return;
        event.accepted = true;
    }
}
