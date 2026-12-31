// A label whose value rolls over instead of jumping. Set `value`, not `text`.
import QtQuick
import qs.styles

Label {
    id: root
    property string value
    property real shift: 0
    transform: Translate { y: root.shift }
    Component.onCompleted: text = value
    onValueChanged: if (text !== "") roll.restart()

    SequentialAnimation {
        id: roll
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 0; duration: Theme.fast; easing.type: Easing.InQuad }
            NumberAnimation { target: root; property: "shift"; to: -root.height * 0.12; duration: Theme.fast; easing.type: Easing.InQuad }
        }
        ScriptAction { script: { root.text = root.value; root.shift = root.height * 0.12; } }
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: Theme.slow; easing.type: Theme.enter }
            NumberAnimation { target: root; property: "shift"; to: 0; duration: Theme.slow; easing.type: Theme.enter }
        }
    }
}
