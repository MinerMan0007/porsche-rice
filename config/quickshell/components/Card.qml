// Translucent surface with a hairline border and a faint top highlight.
import QtQuick
import qs.styles

Rectangle {
    property color tone: Theme.panel
    radius: Theme.radiusLarge
    border.width: 1
    border.color: Theme.hairline
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.tint(tone, Theme.alpha(Theme.purple, 0.07)) }
        GradientStop { position: 1; color: tone }
    }
}
