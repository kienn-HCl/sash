// A small square icon button for cards (mute, menu).
import QtQuick
import "../common"

Rectangle {
    id: button
    property string icon
    property bool active: false
    signal clicked()

    width: 30; height: 30; radius: 8
    color: active ? Theme.primary : mouse.containsMouse ? Theme.surfaceVariant : "transparent"
    border.color: active ? Theme.primary : Theme.outline

    Icon {
        anchors.centerIn: parent
        icon: button.icon
        size: 15
        color: button.active ? Theme.onPrimary : Theme.text
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
}
