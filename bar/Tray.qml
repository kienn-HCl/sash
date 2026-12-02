// Tray icons of other apps in one rounded group. Left click activates, right click opens the
// app's menu.
import QtQuick
import Winq.Services.SystemTray
import "../common"

Item {
    width: Theme.barWidth
    height: group.height + 4
    visible: SystemTray.items.length > 0

    Rectangle {
        id: group
        anchors.centerIn: parent
        width: 32
        height: icons.implicitHeight + 12
        radius: 10
        color: Theme.surfaceVariant

        Column {
            id: icons
            anchors.centerIn: parent
            spacing: 4

            Repeater {
                model: SystemTray.items
                Item {
                    required property var modelData
                    width: 26; height: 22
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: Theme.text
                        opacity: mouse.containsMouse ? 0.10 : 0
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
    }
}
