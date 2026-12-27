// Icon glyph from the Nerd Font.
import QtQuick
import qs.styles

Text {
    color: Theme.text
    font.family: Theme.mono
    font.pixelSize: 16
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Behavior on color { ColorAnimation { duration: Theme.fast } }
}
