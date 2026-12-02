// A button down the bar: an icon (and optional small label) on a rounded background.
// `active` marks a toggle that is on: the background takes the primary color.
import QtQuick
import "../common"

Item {
    id: button

    property string icon
    property string label
    property bool active: false
    property color iconColor: Theme.text
    signal clicked(var mouse)
    signal scrolled(var wheel)

    width: Theme.barWidth
    height: column.implicitHeight + 12

    Rectangle {
        id: background
        anchors.centerIn: parent
        width: 32
        height: parent.height - 4
        radius: 10
        color: button.active ? Theme.primary : Theme.surfaceVariant
        Behavior on color { ColorAnimation { duration: 120 } }

        // Hover: a faint wash of the text color, visible on dark and light presets alike.
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: button.active ? Theme.onPrimary : Theme.text
            opacity: mouse.containsMouse ? 0.10 : 0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 1
        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            icon: button.icon
            color: button.active ? Theme.onPrimary : button.iconColor
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: button.label !== ""
            text: button.label
            color: button.active ? Theme.onPrimary : Theme.text
            font.pixelSize: Theme.fontSmall
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => button.clicked(m)
        onWheel: w => button.scrolled(w)
    }
}
