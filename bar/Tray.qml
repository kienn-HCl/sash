// Tray icons, tucked away like the taskbar's overflow: a ">" button opens a popup to the right
// of the bar with the icons in a grid. Left click activates an app (and closes the popup),
// right click opens the app's menu.
import QtQuick
import Winq
import Winq.Services.ActiveWindow
import Winq.Services.SystemTray
import "../common"

BarButton {
    id: trayButton
    icon: Icons.caretRight
    active: popup.visible
    visible: SystemTray.items.length > 0
    onClicked: popup.visible = !popup.visible

    PopupWindow {
        id: popup
        readonly property int columns: Math.min(6, Math.max(1, SystemTray.items.length))
        // After a right click the app shows its menu and takes the focus, which would dismiss the
        // popup. Stay open while a menu is open (and for a moment while it appears); once it is
        // gone, close unless winq or an untitled window of that app (a custom menu) is in front.
        property string menuOwner: ""
        property double menuSince: 0

        function evaluateMenu() {
            if (menuOwner === "" || ActiveWindow.menuOpen || Date.now() - menuSince < 800)
                return
            const exe = ActiveWindow.exe.toLowerCase()
            if (exe === "winq.exe" || (exe === menuOwner && ActiveWindow.title === ""))
                return
            visible = false
        }

        anchor.item: trayButton
        anchor.edges: Edges.Right
        anchor.gravity: Edges.Right
        anchor.margin: 10
        implicitWidth: grid.implicitWidth + 20
        implicitHeight: grid.implicitHeight + 20
        grabFocus: true
        color: "transparent"
        onDismissed: if (menuOwner === "") visible = false
        onVisibleChanged: if (!visible) menuOwner = ""

        Connections {
            target: ActiveWindow
            enabled: popup.menuOwner !== ""
            function onChanged() { popup.evaluateMenu() }
        }
        Timer { id: menuGrace; interval: 850; onTriggered: popup.evaluateMenu() }

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: Theme.surface
            border.color: Theme.outline

            Grid {
                id: grid
                anchors.centerIn: parent
                columns: popup.columns
                spacing: 4

                Repeater {
                    model: SystemTray.items
                    Item {
                        required property var modelData
                        width: 32; height: 32
                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: Theme.text
                            opacity: mouse.containsMouse ? 0.10 : 0
                        }
                        Image {
                            anchors.centerIn: parent
                            width: 18; height: 18
                            sourceSize: Qt.size(18, 18)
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
                                if (button === "left")
                                    popup.visible = false
                                else if (button === "right") {
                                    popup.menuOwner = parent.modelData.exe.toLowerCase()
                                    popup.menuSince = Date.now()
                                    menuGrace.restart()
                                }
                            }
                            onDoubleClicked: {
                                SystemTray.click(parent.modelData.key, "double")
                                popup.visible = false
                            }
                        }
                    }
                }
            }
        }
    }
}
