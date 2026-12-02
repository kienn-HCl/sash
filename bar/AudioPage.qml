// Control center page: output / input devices and per-application volume.
import QtQuick
import Winq.Services.Audio
import "../common"

Item {
    id: page

    Row {
        id: endpoints
        width: parent.width
        spacing: 12
        EndpointCard {
            width: (parent.width - parent.spacing) / 2
            title: "出力"
            endpoint: Audio.sink
            devices: Audio.sinks
            iconOn: Icons.speakerHigh
            iconOff: Icons.speakerMuted
            onChooseDevice: id => Audio.setDefaultSink(id)
        }
        EndpointCard {
            width: (parent.width - parent.spacing) / 2
            title: "入力"
            endpoint: Audio.source
            devices: Audio.sources
            iconOn: Icons.microphone
            iconOff: Icons.microphoneOff
            onChooseDevice: id => Audio.setDefaultSource(id)
        }
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; top: endpoints.bottom; topMargin: 12; bottom: parent.bottom }
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        Text {
            id: appsTitle
            x: 14; y: 12
            text: "アプリ別音量"
            color: Theme.text
            font.pixelSize: 15; font.bold: true
        }
        Text {
            anchors { top: appsTitle.bottom; topMargin: 16; horizontalCenter: parent.horizontalCenter }
            visible: appsColumn.height === 0
            text: "音を出しているアプリはありません。"
            color: Theme.textDim
            font.pixelSize: 12
        }
        // Only applications playing sound (the session is active), like the volume flyout.
        Flickable {
            anchors { left: parent.left; right: parent.right; top: appsTitle.bottom; bottom: parent.bottom; margins: 10; topMargin: 10 }
            clip: true
            contentHeight: appsColumn.height
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: appsColumn
                width: parent.width
                spacing: 8
                Repeater {
                    model: Audio.sessions
                    AppVolumeRow {
                        required property var modelData
                        width: appsColumn.width
                        session: modelData
                        visible: modelData.active && !modelData.system
                    }
                }
            }
        }
    }
}
