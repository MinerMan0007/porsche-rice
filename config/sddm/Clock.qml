// The desktop clock, without the weather.
import QtQuick
import "."

Column {
    id: root
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    component Digits: Text {
        color: Look.text
        font { family: Look.ui; pixelSize: 148; letterSpacing: -7 }
        textFormat: Text.PlainText
        verticalAlignment: Text.AlignVCenter
    }
    component Day: Digits { font { pixelSize: 21; letterSpacing: 0 } }

    spacing: 2
    Row {
        Digits { text: Qt.formatDateTime(root.now, "HH"); font.weight: Font.Bold }
        Digits { text: ":"; font { pixelSize: 132; weight: Font.Light; letterSpacing: 0 } color: Look.primary; leftPadding: 8; rightPadding: 2 }
        Digits { text: Qt.formatDateTime(root.now, "mm"); font.weight: Font.Light }
    }
    Row {
        leftPadding: 8
        spacing: 12
        Rectangle {
            width: 34; height: 3; radius: 2
            anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Look.secondary }
                GradientStop { position: 1; color: Look.primary }
            }
        }
        Day { text: Qt.formatDateTime(root.now, "dddd"); font.weight: Font.DemiBold }
        Day { text: Qt.formatDateTime(root.now, "d MMMM yyyy"); color: Look.alpha(Look.text, 0.7) }
    }
}
