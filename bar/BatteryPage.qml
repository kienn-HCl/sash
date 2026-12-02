// Control center page: battery status and the Windows power mode.
import QtQuick
import Winq.Services.Power
import "../common"

Item {
    id: page
    property bool active: false

    // The charge rate has no change event.
    Timer { interval: 5000; repeat: true; running: page.active; triggeredOnStart: true; onTriggered: Power.refresh() }

    function duration(s) {
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60)
        return h > 0 ? h + " 時間 " + m + " 分" : m + " 分"
    }

    Rectangle {
        id: status
        width: parent.width
        height: 168
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        Row {
            x: 18; y: 16
            spacing: 14
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                icon: Power.charging ? Icons.batteryCharging : Power.percent > 80 ? Icons.batteryFull : Power.percent > 55 ? Icons.batteryHigh
                    : Power.percent > 30 ? Icons.batteryMedium : Power.percent > 10 ? Icons.batteryLow : Icons.batteryEmpty
                size: 40
                color: Power.percent <= 15 && !Power.pluggedIn ? Theme.danger : Theme.primary
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    text: Power.percent + "%"
                    color: Theme.text
                    font.pixelSize: 26; font.bold: true
                }
                Text {
                    text: (Power.charging ? "充電中" : Power.pluggedIn ? "電源に接続（充電していません）" : "バッテリー駆動")
                          + (Power.secondsRemaining >= 0 ? " ・ 残り " + page.duration(Power.secondsRemaining) : "")
                    color: Theme.textDim
                    font.pixelSize: 12
                }
            }
        }

        Grid {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 16 }
            columns: 2
            columnSpacing: 24
            readonly property real cell: (width - columnSpacing) / 2
            InfoRow {
                width: parent.cell; label: Power.rate >= 0 ? "充電の電力" : "消費電力"
                value: Power.rate !== 0 ? Math.abs(Power.rate).toFixed(1) + " W" : ""
            }
            InfoRow { width: parent.cell; label: "電池の状態"; value: Power.health > 0 ? Power.health + "%" : "" }
            InfoRow {
                width: parent.cell; label: "満充電容量"
                value: Power.fullCapacity > 0 ? (Power.fullCapacity / 1000).toFixed(1) + " Wh" : ""
            }
            InfoRow {
                width: parent.cell; label: "設計容量"
                value: Power.designCapacity > 0 ? (Power.designCapacity / 1000).toFixed(1) + " Wh" : ""
            }
            InfoRow { width: parent.cell; label: "充放電回数"; value: Power.cycleCount > 0 ? Power.cycleCount + " 回" : "" }
            InfoRow { width: parent.cell; label: "省電力モード"; value: Power.batterySaver ? "オン" : "オフ" }
        }
    }

    Rectangle {
        id: modeCard
        anchors { left: parent.left; right: parent.right; top: status.bottom; topMargin: 12 }
        height: 112
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        Text {
            id: modeTitle
            x: 14; y: 12
            text: "電源モード"
            color: Theme.text
            font.pixelSize: 15; font.bold: true
        }
        Text {
            anchors { left: modeTitle.right; leftMargin: 8; baseline: modeTitle.baseline }
            text: Power.pluggedIn ? "（電源接続時）" : "（バッテリー駆動時）"
            color: Theme.textDim
            font.pixelSize: 11
        }
        Row {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
            spacing: 8
            Repeater {
                model: [
                    { id: "efficiency", icon: Icons.leaf, title: "省電力" },
                    { id: "balanced", icon: Icons.scales, title: "バランス" },
                    { id: "performance", icon: Icons.rocket, title: "パフォーマンス" }
                ]
                Rectangle {
                    required property var modelData
                    readonly property bool selected: Power.powerMode === modelData.id
                    width: (parent.width - 2 * parent.spacing) / 3
                    height: 52
                    radius: 10
                    color: selected ? Theme.primary : modeMouse.containsMouse ? Theme.surfaceVariant : "transparent"
                    border.color: selected ? Theme.primary : Theme.outline
                    Column {
                        anchors.centerIn: parent
                        spacing: 2
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; icon: modelData.icon; color: selected ? Theme.onPrimary : Theme.text }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.title
                            color: selected ? Theme.onPrimary : Theme.text
                            font.pixelSize: 12
                        }
                    }
                    MouseArea { id: modeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: Power.powerMode = modelData.id }
                }
            }
        }
    }

    Rectangle {
        anchors { right: parent.right; bottom: parent.bottom }
        width: settingsRow.implicitWidth + 20; height: 30; radius: 8
        color: settingsMouse.containsMouse ? Theme.surfaceVariant : "transparent"
        border.color: Theme.outline
        Row {
            id: settingsRow
            anchors.centerIn: parent
            spacing: 6
            Icon { icon: Icons.gear; size: 14; anchors.verticalCenter: parent.verticalCenter }
            Text { text: "電源とバッテリーの設定"; color: Theme.text; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea { id: settingsMouse; anchors.fill: parent; hoverEnabled: true; onClicked: Qt.openUrlExternally("ms-settings:powersleep") }
    }
}
