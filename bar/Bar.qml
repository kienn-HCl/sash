// The vertical bar along the left edge, on every monitor.
//   top:    CPU, now playing, workspaces
//   middle: clock (click: control center)
//   bottom: keep awake, network, Bluetooth, volume, battery, tray, search
import QtQuick
import Winq
import Winq.Services.Audio
import Winq.Services.Bluetooth
import Winq.Services.Network
import Winq.Services.Power
import "../common"

ShellRoot {
    id: root
    signal launcherRequested()

    Taskbar { autoHide: true }

    Variants {
        model: Screens.all

        PanelWindow {
            id: panel
            required property ShellScreen modelData
            screen: modelData
            anchors { left: true; top: true; bottom: true }
            margins { left: Theme.barMargin; top: Theme.barMargin; bottom: Theme.barMargin }
            implicitWidth: Theme.barWidth
            exclusiveZone: Theme.barWidth   // reserved from the screen edge: margin + this
            color: "transparent"

            // The bar itself: a rounded slab floating off the edges.
            Rectangle {
                anchors.fill: parent
                radius: Theme.barMargin > 0 ? Theme.radius : 0
                color: Theme.background
            }

            Column {
                id: topSection
                anchors { top: parent.top; topMargin: 8 }
                spacing: 12
                CpuWidget {}
                MediaWidget {
                    id: mediaWidget
                    onPageRequested: controlCenter.show("media", mediaWidget)
                }
                Workspaces { screen: panel.modelData }
            }

            // Centered, but pushed aside when the top or bottom section reaches the middle.
            ClockWidget {
                id: clock
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.max(topSection.y + topSection.height + 12,
                            Math.min((panel.height - height) / 2, bottomSection.y - height - 12))
                onClicked: controlCenter.show("calendar")
            }

            Column {
                id: bottomSection
                anchors { bottom: parent.bottom; bottomMargin: 8 }
                spacing: 2

                BarButton {
                    icon: Icons.coffee
                    active: Power.keepAwake
                    onClicked: Power.keepAwake = !Power.keepAwake
                }
                BarButton {
                    id: networkButton
                    icon: !Network.connected ? Icons.wifiOff
                        : Network.type === "wifi" ? (Network.signalBars >= 4 ? Icons.wifiHigh : Network.signalBars >= 2 ? Icons.wifiMedium : Icons.wifiLow)
                        : Icons.network
                    label: Network.type === "ethernet" ? Network.name.slice(0, 4) : ""
                    iconColor: Network.connected ? Theme.text : Theme.danger
                    onClicked: controlCenter.show("network", networkButton)
                }
                BarButton {
                    visible: Bluetooth.available
                    icon: !Bluetooth.enabled ? Icons.bluetoothOff : Bluetooth.connectedCount > 0 ? Icons.bluetoothConnected : Icons.bluetooth
                    iconColor: Bluetooth.enabled ? Theme.text : Theme.textDim
                    onClicked: Bluetooth.openSettings()
                }
                BarButton {
                    id: volumeButton
                    icon: Audio.sink.muted ? Icons.speakerMuted : Audio.sink.volume > 0.6 ? Icons.speakerHigh : Audio.sink.volume > 0.2 ? Icons.speakerLow : Icons.speakerNone
                    label: Math.round(Audio.sink.volume * 100)
                    // Left: the audio page; right: mute.
                    onClicked: m => {
                        if (m.button === Qt.RightButton)
                            Audio.sink.muted = !Audio.sink.muted
                        else
                            controlCenter.show("audio", volumeButton)
                    }
                    onScrolled: w => Audio.sink.volume += w.angleDelta.y > 0 ? 0.02 : -0.02
                }
                BarButton {
                    id: batteryButton
                    visible: Power.hasBattery
                    icon: Power.charging ? Icons.batteryCharging : Power.percent > 80 ? Icons.batteryFull : Power.percent > 55 ? Icons.batteryHigh
                        : Power.percent > 30 ? Icons.batteryMedium : Power.percent > 10 ? Icons.batteryLow : Icons.batteryEmpty
                    label: Power.percent + "%"
                    iconColor: Power.percent <= 15 && !Power.pluggedIn ? Theme.danger : Theme.text
                    onClicked: controlCenter.show("battery", batteryButton)
                }
                Tray { attachBounds: attachBounds }
                BarButton {
                    icon: Icons.search
                    onClicked: root.launcherRequested()
                }
            }

            // Panels attached to the bar must join it along the straight part of its edge (between
            // the rounded corners) and may extend to the right.
            Item {
                id: attachBounds
                y: Theme.barMargin > 0 ? Theme.radius : 0
                width: 10000
                height: parent.height - 2 * y
            }

            // Where the control center attaches: the bar's right edge, level with the clock.
            Item {
                id: clockRow
                width: parent.width
                y: clock.y
                height: clock.height
            }

            ControlCenter {
                id: controlCenter
                homeItem: clockRow
                boundsItem: attachBounds
            }

            // winqc ipc call bar controlCenter  (other monitors: bar-<n>)
            IpcHandler {
                target: panel.modelData.primary ? "bar" : "bar-" + Screens.all.indexOf(panel.modelData)
                function controlCenter() { controlCenter.show("calendar") }
                function theme() { controlCenter.show("theme") }
                function weather() { controlCenter.show("weather") }
                function media() { controlCenter.show("media", mediaWidget) }
                function audio() { controlCenter.show("audio", volumeButton) }
                function network() { controlCenter.show("network", networkButton) }
                function battery() { controlCenter.show("battery", batteryButton) }
            }
        }
    }
}
