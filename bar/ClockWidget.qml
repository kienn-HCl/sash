// Hours over minutes in a pill. Click opens the control center.
import QtQuick
import Winq
import "../common"

Rectangle {
    id: clockWidget
    signal clicked()

    SystemClock { id: clock; precision: SystemClock.Minutes }

    width: 32
    height: column.implicitHeight + 12
    radius: 10
    color: mouse.containsMouse ? Qt.lighter(Theme.surfaceVariant, 1.15) : Theme.surfaceVariant

    Column {
        id: column
        anchors.centerIn: parent
        Repeater {
            model: [Qt.formatTime(clock.date, "hh"), Qt.formatTime(clock.date, "mm")]
            Text {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                color: Theme.text
                font.pixelSize: 15
            }
        }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: clockWidget.clicked() }
}
