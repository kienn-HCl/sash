// One application's volume in the audio page.
import QtQuick
import Winq.Services.Audio
import "../common"

Rectangle {
    id: row
    property var session

    height: 54
    radius: 8
    color: Theme.surface

    Item {
        id: iconBox
        x: 10; anchors.verticalCenter: parent.verticalCenter
        width: 28; height: 28
        Image {
            id: appIcon
            anchors.fill: parent
            source: row.session.icon
            sourceSize: Qt.size(28, 28)
            visible: status === Image.Ready
        }
        Icon {
            anchors.centerIn: parent
            visible: !appIcon.visible
            icon: row.session.system ? Icons.speakerHigh : Icons.appWindow
            size: 20
        }
    }
    Text {
        id: name
        anchors { left: iconBox.right; leftMargin: 10; right: percent.left; rightMargin: 8; top: parent.top; topMargin: 8 }
        text: row.session.name
        color: Theme.text
        font.pixelSize: 13; font.bold: true
        elide: Text.ElideRight
    }
    Text {
        id: percent
        anchors { right: muteButton.left; rightMargin: 10; verticalCenter: name.verticalCenter }
        text: Math.round(row.session.volume * 100) + "%"
        color: Theme.text
        font.pixelSize: 12; font.bold: true
    }
    VolumeSlider {
        anchors { left: iconBox.right; leftMargin: 2; right: muteButton.left; rightMargin: 4; top: name.bottom; topMargin: 2 }
        dimmed: row.session.muted
        value: row.session.volume
        onMoved: row.session.volume = value
    }
    SmallButton {
        id: muteButton
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        icon: row.session.muted ? Icons.speakerMuted : Icons.speakerHigh
        active: row.session.muted
        onClicked: row.session.muted = !row.session.muted
    }
}
