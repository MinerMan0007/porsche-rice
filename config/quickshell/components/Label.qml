// Base text. Set `mono: true` for technical values.
import QtQuick
import qs.styles

Text {
    property bool mono: false
    color: Theme.text
    font.family: mono ? Theme.mono : Theme.ui
    font.pixelSize: 13
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
