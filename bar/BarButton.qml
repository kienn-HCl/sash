// An icon with an optional small label underneath, as used down the bar.
import QtQuick
import "../common"

Item {
    id: button

    property string icon
    property string label
    property color iconColor: Theme.text
    signal clicked(var mouse)
    signal scrolled(var wheel)

    width: Theme.barWidth
    height: column.implicitHeight + 8

    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        radius: 8
        color: Theme.surfaceVariant
        visible: mouse.containsMouse
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 1
        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            icon: button.icon
            color: button.iconColor
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: button.label !== ""
            text: button.label
            color: Theme.text
            font.pixelSize: Theme.fontSmall
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => button.clicked(m)
        onWheel: w => button.scrolled(w)
    }
}
