// emakiWM workspaces of one monitor: numbered dots, the active one a tall pill.
import QtQuick
import Winq
import Winq.Services.EmakiWM
import "../common"

Column {
    id: workspaces
    property ShellScreen screen
    spacing: 4
    width: Theme.barWidth

    EmakiWMMonitor { id: wm; screen: workspaces.screen }

    Repeater {
        model: wm.workspaces
        Rectangle {
            required property var modelData
            anchors.horizontalCenter: parent.horizontalCenter
            width: modelData.active ? 24 : 20
            height: modelData.active ? 44 : 20
            radius: width / 2
            color: modelData.active ? Theme.primary : modelData.empty ? Theme.surfaceVariant : Theme.secondary
            Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                text: modelData.index + 1
                font.pixelSize: Theme.fontSmall
                // Empty workspaces differ by their fill; their number stays fully readable.
                color: modelData.active ? Theme.onPrimary : modelData.empty ? Theme.text : Theme.onSecondary
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                // workspace <n> <monitor>, both 1-based (emakiWM 0.5.0+)
                onClicked: EmakiWM.send("workspace " + (modelData.index + 1) + " " + (wm.index + 1))
            }
        }
    }
}
