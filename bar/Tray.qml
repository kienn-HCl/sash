// Tray icons of other apps, top to bottom. Left click activates, right click opens the app's menu.
import QtQuick
import Winq.Services.SystemTray
import "../common"

Column {
    spacing: 6
    width: Theme.barWidth

    Repeater {
        model: SystemTray.items
        Item {
            required property var modelData
            width: Theme.barWidth; height: 22
            Rectangle {
                anchors.centerIn: parent
                width: 26; height: 22; radius: 6
                color: Theme.surfaceVariant
                visible: mouse.containsMouse
            }
            Image {
                anchors.centerIn: parent
                width: 16; height: 16
                sourceSize: Qt.size(16, 16)
                source: modelData.icon
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: m => {
                    const p = mapToGlobal(m.x, m.y)
                    const button = m.button === Qt.RightButton ? "right" : m.button === Qt.MiddleButton ? "middle" : "left"
                    SystemTray.click(parent.modelData.key, button, p.x, p.y)
                }
                onDoubleClicked: SystemTray.click(parent.modelData.key, "double")
            }
        }
    }
}
