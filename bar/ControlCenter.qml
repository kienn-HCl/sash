// The control center: grows out of the bar next to the clock (see AttachedPanel).
import QtQuick
import Winq
import Winq.Services.Power
import "../common"

AttachedPanel {
    id: center

    property string page: "calendar"

    panelWidth: 600
    panelHeight: 440

    readonly property var pages: [
        { id: "media", icon: Icons.music, title: "メディア" },
        { id: "audio", icon: Icons.speakerHigh, title: "音声" },
        { id: "network", icon: Icons.wifiHigh, title: "ネットワーク" },
        { id: "battery", icon: Icons.batteryHigh, title: "バッテリー" },
        { id: "calendar", icon: Icons.calendar, title: "カレンダー" },
        { id: "weather", icon: Icons.cloudSun, title: "天気" },
        { id: "theme", icon: Icons.palette, title: "テーマ" }
    ]

    // Where the panel grows from unless show() is given an item (the clock).
    property Item homeItem
    anchorItem: homeItem

    // Open on a given page, next to `item` (default: homeItem); if it is already showing that
    // page, close.
    function show(name, item) {
        if (visible && page === name) {
            visible = false
            return
        }
        anchorItem = item || homeItem
        page = name
        visible = true
    }

    Item {
        anchors.fill: parent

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
                    // No battery page on desktops.
                    model: center.pages.filter(p => p.id !== "battery" || Power.hasBattery)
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

        AudioPage {
            visible: center.page === "audio"
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
        }

        MediaPage {
            visible: center.page === "media"
            active: center.visible && visible
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
        }

        NetworkPage {
            visible: center.page === "network"
            active: center.visible && visible
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
        }

        BatteryPage {
            visible: center.page === "battery"
            active: center.visible && visible
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
        }

        WeatherPage {
            visible: center.page === "weather"
            active: center.visible && visible
            x: rail.x + rail.width + 12
            y: 56
            width: parent.width - x - 12
            height: parent.height - y - 12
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
