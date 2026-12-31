// Translucent surface with a hairline border and a faint top highlight.
import QtQuick
import qs.styles

Rectangle {
    id: root
    property color tone: Theme.panel
    property bool lively: false    // the border lights up under the pointer
    property bool pressed: false
    radius: Theme.radiusLarge
    border.width: 1
    border.color: lively && hover.hovered ? Theme.alpha(Theme.pink, 0.5) : Theme.hairline
    scale: pressed ? 0.97 : 1
    Behavior on border.color { ColorAnimation { duration: Theme.normal } }
    Behavior on scale { enabled: root.lively; NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
    HoverHandler { id: hover; enabled: root.lively }
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.tint(tone, Theme.alpha(Theme.purple, 0.07)) }
        GradientStop { position: 1; color: tone }
    }
}
