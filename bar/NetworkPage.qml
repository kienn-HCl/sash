// Control center page: the current connection and Wi-Fi networks.
import QtQuick
import QtQuick.Controls.Basic
import Winq.Services.Network
import "../common"

Item {
    id: page
    property bool active: false   // the page is showing: scan now and then

    property string expanded: ""  // SSID whose password field is open
    property string failedSsid: ""
    property string failedReason: ""

    function wifiIcon(signal) {
        return signal >= 70 ? Icons.wifiHigh : signal >= 40 ? Icons.wifiMedium : Icons.wifiLow
    }
    function connectTo(net) {
        failedSsid = ""
        if (net.known || net.auth === "open") {
            expanded = ""
            Network.connectWifi(net.ssid)
        } else if (net.auth === "") {
            Qt.openUrlExternally("ms-settings:network-wifi")   // enterprise etc.
        } else {
            expanded = expanded === net.ssid ? "" : net.ssid
        }
    }

    onActiveChanged: if (active) Network.scan()
    Timer { interval: 15000; repeat: true; running: page.active && Network.wifiEnabled; onTriggered: Network.scan() }
    Connections {
        target: Network
        function onWifiConnected(ssid) { page.expanded = ""; page.failedSsid = "" }
        function onWifiConnectFailed(ssid, reason) { page.failedSsid = ssid; page.failedReason = reason; page.expanded = ssid }
    }

    // Current connection
    Rectangle {
        id: current
        width: parent.width
        height: currentColumn.implicitHeight + 24
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        Column {
            id: currentColumn
            x: 14; y: 12
            width: parent.width - 28
            spacing: 2
            Row {
                spacing: 10
                height: 36
                Rectangle {
                    width: 34; height: 34; radius: 10
                    color: Network.connected ? Theme.primary : Theme.surfaceVariant
                    Icon {
                        anchors.centerIn: parent
                        icon: Network.type === "wifi" ? page.wifiIcon(Network.signalBars * 20) : Network.type === "none" ? Icons.wifiOff : Icons.network
                        color: Network.connected ? Theme.onPrimary : Theme.text
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: Network.type === "none" ? "未接続" : (Network.ssid || Network.name)
                        color: Theme.text
                        font.pixelSize: 14; font.bold: true
                    }
                    Text {
                        text: ({ internet: "インターネットに接続済み", constrained: "接続が制限されています", local: "ローカルのみ（インターネットなし）", none: "ネットワークに接続されていません" })[Network.connectivity]
                              + (Network.type === "ethernet" ? " ・ 有線" : Network.type === "wifi" ? " ・ Wi-Fi" : "")
                        color: Theme.textDim
                        font.pixelSize: 11
                    }
                }
            }
            Item { width: 1; height: 4 }
            Grid {
                width: parent.width
                columns: 2
                columnSpacing: 24
                rowSpacing: 0
                visible: Network.type !== "none"
                readonly property real cell: (width - columnSpacing) / 2
                InfoRow { width: parent.cell; label: "IPv4"; value: Network.details.ipv4 || "" }
                InfoRow { width: parent.cell; label: "ゲートウェイ"; value: Network.details.gateway || "" }
                InfoRow { width: parent.cell; label: "IPv6"; value: Network.details.ipv6 || "" }
                InfoRow { width: parent.cell; label: "速度"; value: Network.details.linkSpeed ? Network.details.linkSpeed + " Mbps" : "" }
                InfoRow { width: parent.cell; label: "アダプター"; value: Network.details.adapter || "" }
                InfoRow { width: parent.cell; label: "MAC"; value: Network.details.mac || "" }
            }
        }
    }

    // Wi-Fi
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: current.bottom; topMargin: 12; bottom: parent.bottom }
        radius: 12
        color: "transparent"
        border.color: Theme.outline

        Text {
            id: wifiTitle
            x: 14; y: 12
            text: "Wi-Fi"
            color: Theme.text
            font.pixelSize: 15; font.bold: true
        }
        SmallButton {
            anchors { right: wifiToggle.left; rightMargin: 8; verticalCenter: wifiTitle.verticalCenter }
            visible: Network.wifiEnabled
            border.color: "transparent"
            icon: Icons.refresh
            onClicked: Network.scan()
        }
        ToggleSwitch {
            id: wifiToggle
            anchors { right: parent.right; rightMargin: 14; verticalCenter: wifiTitle.verticalCenter }
            visible: Network.wifiAvailable
            checked: Network.wifiEnabled
            onToggled: Network.wifiEnabled = !checked
        }

        Column {
            anchors { top: wifiTitle.bottom; topMargin: 20; horizontalCenter: parent.horizontalCenter }
            spacing: 10
            visible: !Network.wifiAvailable || !Network.wifiEnabled || Network.wifiError !== "" || Network.wifiNetworks.length === 0
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: !Network.wifiAvailable ? "Wi-Fi アダプターがありません。"
                    : !Network.wifiEnabled ? "Wi-Fi はオフです。"
                    : Network.wifiError === "location" ? "Wi-Fi の一覧を見るには、位置情報へのアクセスを許可してください。"
                    : "Wi-Fi を探しています…"
                color: Theme.textDim
                font.pixelSize: 12
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: Network.wifiEnabled && Network.wifiError === "location"
                width: locText.implicitWidth + 24; height: 28; radius: 8
                color: Theme.surfaceVariant
                Text { id: locText; anchors.centerIn: parent; text: "位置情報の設定を開く"; color: Theme.text; font.pixelSize: 12 }
                MouseArea { anchors.fill: parent; onClicked: Qt.openUrlExternally("ms-settings:privacy-location") }
            }
        }

        ListView {
            anchors { left: parent.left; right: parent.right; top: wifiTitle.bottom; bottom: parent.bottom; margins: 10; topMargin: 10 }
            visible: Network.wifiEnabled && Network.wifiError === ""
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            model: Network.wifiNetworks
            delegate: Rectangle {
                id: netRow
                required property var modelData
                readonly property bool open: page.expanded === modelData.ssid
                width: ListView.view.width
                height: open ? 84 : 40
                radius: 8
                color: modelData.connected ? Theme.surfaceVariant : rowMouse.containsMouse || open ? Theme.surface : "transparent"

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: if (!netRow.modelData.connected) page.connectTo(netRow.modelData)
                }
                Icon {
                    id: sig
                    x: 10; y: 11
                    icon: page.wifiIcon(netRow.modelData.signal)
                    color: netRow.modelData.connected ? Theme.primary : Theme.text
                }
                Text {
                    anchors { left: sig.right; leftMargin: 10; right: status.left; rightMargin: 8; verticalCenter: sig.verticalCenter }
                    text: netRow.modelData.ssid
                    color: Theme.text
                    font.pixelSize: 13; font.bold: netRow.modelData.connected
                    elide: Text.ElideRight
                }
                Row {
                    id: status
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: sig.verticalCenter }
                    spacing: 8
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Network.connectingTo === netRow.modelData.ssid ? "接続中…"
                            : netRow.modelData.connected ? "接続済み"
                            : netRow.modelData.known ? "保存済み" : ""
                        color: Theme.textDim
                        font.pixelSize: 11
                    }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: netRow.modelData.secured
                        icon: Icons.lock; size: 13
                        color: Theme.textDim
                    }
                    Rectangle {
                        visible: netRow.modelData.connected
                        width: dcText.implicitWidth + 16; height: 24; radius: 6
                        color: dcMouse.containsMouse ? Theme.background : "transparent"
                        border.color: Theme.outline
                        Text { id: dcText; anchors.centerIn: parent; text: "切断"; color: Theme.text; font.pixelSize: 11 }
                        MouseArea { id: dcMouse; anchors.fill: parent; hoverEnabled: true; onClicked: Network.disconnectWifi() }
                    }
                }

                // Password for a new secured network.
                Item {
                    visible: netRow.open
                    x: 38; y: 42
                    width: parent.width - x - 8; height: 34
                    TextField {
                        id: password
                        anchors { left: parent.left; right: eyeButton.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        height: 30
                        placeholderText: page.failedSsid === netRow.modelData.ssid ? "接続できませんでした。もう一度入力してください" : "パスワード"
                        placeholderTextColor: page.failedSsid === netRow.modelData.ssid ? Theme.danger : Theme.textDim
                        echoMode: eyeButton.shown ? TextInput.Normal : TextInput.Password
                        color: Theme.text
                        font.pixelSize: 12
                        background: Rectangle { radius: 6; color: Theme.background; border.color: password.activeFocus ? Theme.primary : Theme.outline }
                        onAccepted: if (text !== "") Network.connectWifi(netRow.modelData.ssid, text)
                        onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                    }
                    SmallButton {
                        id: eyeButton
                        property bool shown: false
                        anchors { right: go.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        icon: shown ? Icons.eyeSlash : Icons.eye
                        onClicked: shown = !shown
                    }
                    Rectangle {
                        id: go
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: goText.implicitWidth + 20; height: 30; radius: 6
                        color: password.text === "" ? Theme.surfaceVariant : Theme.primary
                        Text { id: goText; anchors.centerIn: parent; text: "接続"; color: password.text === "" ? Theme.textDim : Theme.onPrimary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: if (password.text !== "") Network.connectWifi(netRow.modelData.ssid, password.text) }
                    }
                }
            }
        }
    }
}
