// Output or input device: name, volume, mute, and a menu to choose the default device.
import QtQuick
import QtQuick.Controls.Basic
import Winq.Services.Audio
import "../common"

Rectangle {
    id: card
    required property string title
    required property var endpoint      // Audio.sink / Audio.source
    required property var devices       // Audio.sinks / Audio.sources
    required property string iconOn
    required property string iconOff
    signal chooseDevice(string id)

    radius: 12
    color: "transparent"
    border.color: Theme.outline
    implicitHeight: 96

    Text {
        id: heading
        x: 14; y: 12
        text: card.title
        color: Theme.text
        font.pixelSize: 15; font.bold: true
    }
    Text {
        anchors { left: heading.left; right: menuButton.left; rightMargin: 6; top: heading.bottom; topMargin: 2 }
        text: card.endpoint.available ? card.endpoint.name : "デバイスがありません"
        color: Theme.textDim
        font.pixelSize: 11
        elide: Text.ElideRight
    }
    SmallButton {
        id: menuButton
        anchors { right: parent.right; top: parent.top; margins: 10 }
        border.color: "transparent"
        icon: Icons.dotsVertical
        onClicked: deviceMenu.open()
    }

    VolumeSlider {
        anchors { left: parent.left; leftMargin: 6; right: percent.left; rightMargin: 4; verticalCenter: muteButton.verticalCenter }
        enabled: card.endpoint.available
        dimmed: card.endpoint.muted
        value: card.endpoint.volume
        onMoved: card.endpoint.volume = value
    }
    Text {
        id: percent
        anchors { right: muteButton.left; rightMargin: 8; verticalCenter: muteButton.verticalCenter }
        width: 36
        horizontalAlignment: Text.AlignRight
        text: Math.round(card.endpoint.volume * 100) + "%"
        color: Theme.text
        font.pixelSize: 13; font.bold: true
    }
    SmallButton {
        id: muteButton
        anchors { right: parent.right; bottom: parent.bottom; margins: 12 }
        icon: card.endpoint.muted ? card.iconOff : card.iconOn
        active: card.endpoint.muted
        onClicked: card.endpoint.muted = !card.endpoint.muted
    }

    Popup {
        id: deviceMenu
        x: card.width - width - 8
        y: menuButton.y + menuButton.height + 4
        width: 300
        padding: 6
        background: Rectangle { color: Theme.surface; radius: 10; border.color: Theme.outline }

        ListView {
            id: list
            implicitHeight: contentHeight
            width: parent.width
            model: card.devices
            interactive: false
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 32; radius: 6
                color: rowMouse.containsMouse ? Theme.surfaceVariant : "transparent"
                Icon {
                    id: tick
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    icon: Icons.check; size: 14
                    color: Theme.primary
                    opacity: modelData.isDefault ? 1 : 0
                }
                Text {
                    anchors { left: tick.right; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: modelData.name
                    color: Theme.text
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
                MouseArea {
                    id: rowMouse
                    anchors.fill: parent; hoverEnabled: true
                    onClicked: { card.chooseDevice(modelData.id); deviceMenu.close() }
                }
            }
        }
    }
}
