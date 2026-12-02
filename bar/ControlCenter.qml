// Panel that opens to the right of the bar. Pages are listed in the side rail; for now only the
// calendar exists (media, weather etc. come later).
import QtQuick
import QtQuick.Controls.Basic
import Winq
import "../common"

PopupWindow {
    id: center

    property Item anchorItem
    property string page: "calendar"

    anchor.item: anchorItem
    anchor.edges: Edges.Right
    anchor.gravity: Edges.Right
    anchor.margin: 10
    implicitWidth: 600
    implicitHeight: 440
    grabFocus: true
    color: "transparent"
    onDismissed: visible = false

    readonly property var pages: [
        { id: "calendar", icon: Icons.calendar, title: "カレンダー" },
        { id: "theme", icon: Icons.palette, title: "テーマ" }
    ]

    // Open on a given page; if it is already showing that page, close.
    function show(name) {
        if (visible && page === name) {
            visible = false
            return
        }
        page = name
        visible = true
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Theme.surface
        border.color: Theme.outline

        // Side rail
        Rectangle {
            id: rail
            x: 12; y: 12
            width: 44; height: parent.height - 24
            radius: 12
            color: "transparent"
            border.color: Theme.outline

            Column {
                anchors { top: parent.top; topMargin: 8; horizontalCenter: parent.horizontalCenter }
                spacing: 6
                Repeater {
                    model: center.pages
                    Rectangle {
                        required property var modelData
                        width: 32; height: 32; radius: 8
                        color: center.page === modelData.id ? Theme.primary : "transparent"
                        Icon {
                            anchors.centerIn: parent
                            icon: modelData.icon
                            color: center.page === modelData.id ? Theme.onPrimary : Theme.text
                        }
                        MouseArea { anchors.fill: parent; onClicked: center.page = modelData.id }
                    }
                }
            }
        }

        // Header
        Text {
            x: rail.x + rail.width + 16; y: 18
            text: center.pages.find(p => p.id === center.page).title
            color: Theme.primary
            font.pixelSize: 15
            font.bold: true
        }
        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: 12 }
            width: 30; height: 30; radius: 8
            color: closeMouse.containsMouse ? Theme.surfaceVariant : "transparent"
            border.color: Theme.outline
            Icon { anchors.centerIn: parent; icon: Icons.close; size: 14 }
            MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: center.visible = false }
        }

        CalendarPage {
            visible: center.page === "calendar"
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
            active: center.visible
        }

        ThemePage {
            visible: center.page === "theme"
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
        }
    }
}
