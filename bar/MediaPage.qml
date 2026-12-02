// Control center page: the media the media keys control (cover, title, seek, controls) and
// the volume of the app playing it.
import QtQuick
import QtQuick.Effects
import Winq.Services.Media
import Winq.Services.Audio
import "../common"

Item {
    id: page
    property bool active: false

    // The OS reports the position only now and then; advance it ourselves while playing.
    property real position: Media.position
    property bool seeking: false
    function sync() {
        if (seeking) return
        const elapsed = Media.playing && Media.positionUpdatedAt ? (Date.now() - Media.positionUpdatedAt.getTime()) / 1000 : 0
        position = Math.min(Media.length, Media.position + elapsed)
    }
    Connections { target: Media; function onTimelineChanged() { page.sync() } function onPlaybackChanged() { page.sync() } }
    Timer { interval: 500; repeat: true; running: page.active && Media.playing; onTriggered: page.sync() }
    onActiveChanged: if (active) sync()

    function time(s) {
        s = Math.max(0, Math.floor(s))
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), sec = s % 60
        const mm = h > 0 ? String(m).padStart(2, "0") : String(m)
        return (h > 0 ? h + ":" : "") + mm + ":" + String(sec).padStart(2, "0")
    }
    // "firefox.exe" / "SpotifyAB.SpotifyMusic_zpdnekdrzrea0!Spotify" → a readable name.
    function appName(id) {
        if (!id) return ""
        let n = id.includes("!") ? id.split("!").pop() : id
        n = n.replace(/\.exe$/i, "")
        return n.charAt(0).toUpperCase() + n.slice(1)
    }
    // The audio session of the playing app (matched by executable name), if any.
    readonly property var session: {
        const id = Media.appId.toLowerCase()
        if (!id.endsWith(".exe")) return null
        return Audio.sessions.find(s => s.exePath.toLowerCase().endsWith("\\" + id)) || null
    }

    Text {
        anchors.centerIn: parent
        visible: !Media.available
        text: "再生中のメディアはありません。"
        color: Theme.textDim
        font.pixelSize: 12
    }

    Rectangle {
        anchors.fill: parent
        visible: Media.available
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        // Cover
        Item {
            id: cover
            x: 20; y: 20
            width: 150; height: 150
            Image {
                id: art
                anchors.fill: parent
                source: Media.artUrl
                sourceSize: Qt.size(300, 300)
                fillMode: Image.PreserveAspectCrop
                visible: false
                layer.enabled: true
            }
            Rectangle { id: mask; anchors.fill: parent; radius: 14; visible: false; layer.enabled: true }
            MultiEffect {
                anchors.fill: parent
                source: art
                maskEnabled: true
                maskSource: mask
                visible: Media.artUrl !== ""
            }
            Rectangle {
                anchors.fill: parent
                radius: 14
                color: Theme.surfaceVariant
                visible: Media.artUrl === ""
                Icon { anchors.centerIn: parent; icon: Icons.music; size: 48; color: Theme.textDim }
            }
        }

        // Title, artist, app
        Column {
            anchors { left: cover.right; leftMargin: 18; right: parent.right; rightMargin: 18; verticalCenter: cover.verticalCenter }
            spacing: 4
            Text {
                width: parent.width
                text: page.appName(Media.appId)
                color: Theme.primary
                font.pixelSize: 11; font.bold: true
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: Media.title || "タイトルなし"
                color: Theme.text
                font.pixelSize: 18; font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: [Media.artist, Media.album].filter(s => s).join(" ・ ")
                color: Theme.textDim
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        // Seek bar
        Item {
            id: timeline
            anchors { left: parent.left; right: parent.right; top: cover.bottom; topMargin: 22; leftMargin: 14; rightMargin: 14 }
            height: 38
            visible: Media.length > 0
            VolumeSlider {
                id: seek
                anchors { left: parent.left; right: parent.right; top: parent.top }
                from: 0; to: Math.max(1, Media.length)
                stepSize: 0
                enabled: Media.canSeek
                value: page.position
                onPressedChanged: {
                    page.seeking = pressed
                    if (!pressed) { Media.seek(value); page.position = value }
                }
            }
            Text {
                anchors { left: parent.left; leftMargin: 8; bottom: parent.bottom }
                text: page.time(page.seeking ? seek.value : page.position)
                color: Theme.textDim; font.pixelSize: 11
            }
            Text {
                anchors { right: parent.right; rightMargin: 8; bottom: parent.bottom }
                text: page.time(Media.length)
                color: Theme.textDim; font.pixelSize: 11
            }
        }

        // Controls
        Row {
            id: controls
            anchors { horizontalCenter: parent.horizontalCenter; top: timeline.visible ? timeline.bottom : cover.bottom; topMargin: 14 }
            spacing: 18
            Repeater {
                model: [
                    { icon: Icons.skipBack, enabled: Media.canPrevious, main: false, act: () => Media.previous() },
                    { icon: Media.playing ? Icons.pause : Icons.play, enabled: Media.playing ? Media.canPause : Media.canPlay, main: true, act: () => Media.playPause() },
                    { icon: Icons.skipForward, enabled: Media.canNext, main: false, act: () => Media.next() }
                ]
                Rectangle {
                    required property var modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: modelData.main ? 52 : 40; height: width; radius: width / 2
                    color: modelData.main ? Theme.primary : ctlMouse.containsMouse && modelData.enabled ? Theme.surfaceVariant : "transparent"
                    opacity: modelData.enabled ? 1 : 0.4
                    Icon {
                        anchors.centerIn: parent
                        icon: modelData.icon
                        size: modelData.main ? 24 : 20
                        color: modelData.main ? Theme.onPrimary : Theme.text
                    }
                    MouseArea {
                        id: ctlMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: modelData.enabled
                        onClicked: modelData.act()
                    }
                }
            }
        }

        // Volume of the playing app
        Item {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 14 }
            height: 30
            visible: page.session !== null
            SmallButton {
                id: appMute
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                icon: page.session && page.session.muted ? Icons.speakerMuted : Icons.speakerHigh
                active: page.session ? page.session.muted : false
                onClicked: page.session.muted = !page.session.muted
            }
            VolumeSlider {
                anchors { left: appMute.right; leftMargin: 4; right: appPercent.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                dimmed: page.session ? page.session.muted : false
                value: page.session ? page.session.volume : 0
                onMoved: page.session.volume = value
            }
            Text {
                id: appPercent
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: 40
                horizontalAlignment: Text.AlignRight
                text: page.session ? Math.round(page.session.volume * 100) + "%" : ""
                color: Theme.text
                font.pixelSize: 12; font.bold: true
            }
        }
    }
}
