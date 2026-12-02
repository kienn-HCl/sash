// Now playing: round cover art (click: the media page, right click: play/pause, middle click:
// next) and a thin vertical progress bar.
import QtQuick
import QtQuick.Effects
import Winq.Services.Media
import "../common"

Column {
    id: media
    signal pageRequested()
    visible: Media.available
    spacing: 8
    width: Theme.barWidth

    // The OS reports the position only now and then; advance it ourselves while playing.
    property real position: Media.position
    function sync() {
        const elapsed = Media.playing && Media.positionUpdatedAt ? (Date.now() - Media.positionUpdatedAt.getTime()) / 1000 : 0
        position = Math.min(Media.length, Media.position + elapsed)
    }
    Connections { target: Media; function onTimelineChanged() { media.sync() } function onPlaybackChanged() { media.sync() } }
    Timer { interval: 1000; repeat: true; running: Media.playing && media.visible; onTriggered: media.sync() }

    Item {
        width: 28; height: 28
        anchors.horizontalCenter: parent.horizontalCenter

        Image {
            id: art
            anchors.fill: parent
            source: Media.artUrl
            fillMode: Image.PreserveAspectCrop
            visible: false
            layer.enabled: true
        }
        Rectangle { id: circle; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
        MultiEffect {
            anchors.fill: parent
            source: art
            maskEnabled: true
            maskSource: circle
            visible: Media.artUrl !== ""
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Theme.surfaceVariant
            visible: Media.artUrl === ""
            Icon { anchors.centerIn: parent; icon: Icons.music; size: 14 }
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: m => {
                if (m.button === Qt.RightButton)
                    Media.playPause()
                else if (m.button === Qt.MiddleButton)
                    Media.next()
                else
                    media.pageRequested()
            }
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 3; height: 56; radius: 1.5
        color: Theme.surfaceVariant
        Rectangle {
            width: parent.width; radius: parent.radius
            height: Media.length > 0 ? parent.height * Math.min(1, media.position / Media.length) : 0
            color: Theme.primary
        }
    }
}
