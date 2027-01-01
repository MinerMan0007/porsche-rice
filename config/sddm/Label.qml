// Base text. Names come from the system, so nothing in them is read as markup.
import QtQuick
import "."

Text {
    color: Look.text
    font { family: Look.ui; pixelSize: 14 * Look.size }
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
