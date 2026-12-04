// Control center page: current weather, the next hours and the week (see common/Weather.qml).
import QtQuick
import QtQuick.Controls.Basic
import "../common"

Item {
    id: page
    property bool active: false
    property bool choosing: false    // the place search is open

    onActiveChanged: if (active) Weather.refreshIfStale()
    Timer { interval: 30 * 60 * 1000; repeat: true; running: page.active; onTriggered: Weather.refresh() }

    readonly property bool showSearch: choosing || !Weather.place

    function temp(t) { return Math.round(t) + "°" }
    function placeLabel(p) { return p ? [p.name, p.admin, p.country].filter(s => s).join(", ") : "" }

    // ---- Place search ----
    Item {
        anchors.fill: parent
        visible: page.showSearch

        Text {
            id: searchTitle
            text: Weather.place ? "場所を変更" : "天気を表示する場所を選んでください"
            color: Theme.text
            font.pixelSize: 14; font.bold: true
        }
        TextField {
            id: query
            anchors { left: parent.left; right: searchButton.left; rightMargin: 8; top: searchTitle.bottom; topMargin: 10 }
            height: 34
            placeholderText: "都市名 (例: 東京、Sapporo)"
            placeholderTextColor: Theme.textDim
            color: Theme.text
            font.pixelSize: 13
            background: Rectangle { radius: 8; color: Theme.surface; border.color: query.activeFocus ? Theme.primary : Theme.outline }
            onAccepted: Weather.search(text)
            Keys.onEscapePressed: if (Weather.place) page.choosing = false
        }
        Rectangle {
            id: searchButton
            anchors { right: cancelButton.visible ? cancelButton.left : parent.right; rightMargin: cancelButton.visible ? 8 : 0; verticalCenter: query.verticalCenter }
            width: 70; height: 34; radius: 8
            color: Theme.primary
            Text { anchors.centerIn: parent; text: "検索"; color: Theme.onPrimary; font.pixelSize: 13 }
            MouseArea { anchors.fill: parent; onClicked: Weather.search(query.text) }
        }
        Rectangle {
            id: cancelButton
            visible: Weather.place !== null
            anchors { right: parent.right; verticalCenter: query.verticalCenter }
            width: 80; height: 34; radius: 8
            color: "transparent"
            border.color: Theme.outline
            Text { anchors.centerIn: parent; text: "キャンセル"; color: Theme.text; font.pixelSize: 12 }
            MouseArea { anchors.fill: parent; onClicked: page.choosing = false }
        }

        Text {
            anchors { top: query.bottom; topMargin: 16; horizontalCenter: parent.horizontalCenter }
            visible: results.count === 0
            text: Weather.searching ? "検索しています…" : Weather.error !== "" ? Weather.error
                : query.text !== "" ? "見つかりませんでした。" : "都市名を入れて Enter で検索します。"
            color: Theme.textDim
            font.pixelSize: 12
        }
        ListView {
            id: results
            anchors { left: parent.left; right: parent.right; top: query.bottom; topMargin: 10; bottom: parent.bottom }
            clip: true
            spacing: 2
            model: Weather.searchResults
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 40; radius: 8
                color: resultMouse.containsMouse ? Theme.surfaceVariant : "transparent"
                Icon { id: pin; x: 10; anchors.verticalCenter: parent.verticalCenter; icon: Icons.mapPin; color: Theme.primary }
                Column {
                    anchors { left: pin.right; leftMargin: 10; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    Text { text: modelData.name; color: Theme.text; font.pixelSize: 13; font.bold: true }
                    Text {
                        width: parent.width
                        text: [modelData.admin, modelData.country].filter(s => s).join(", ")
                        color: Theme.textDim; font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }
                MouseArea {
                    id: resultMouse
                    anchors.fill: parent; hoverEnabled: true
                    onClicked: { Weather.setPlace(modelData); page.choosing = false }
                }
            }
        }

        onVisibleChanged: if (visible) { query.text = ""; Weather.searchResults = []; query.forceActiveFocus() }
    }

    // ---- Weather ----
    Item {
        anchors.fill: parent
        visible: !page.showSearch

        Text {
            anchors.centerIn: parent
            visible: !Weather.current
            text: Weather.loading ? "読み込んでいます…" : Weather.error !== "" ? Weather.error : ""
            color: Theme.textDim
            font.pixelSize: 12
        }

        // Now
        Rectangle {
            id: now
            width: parent.width
            height: 100
            radius: 12
            color: "transparent"
            border.color: Theme.outline
            visible: Weather.current !== null

            Icon {
                id: nowIcon
                x: 18; anchors.verticalCenter: parent.verticalCenter
                icon: Weather.current ? Weather.icon(Weather.current.code, Weather.current.isDay) : ""
                size: 48
                color: Theme.primary
            }
            Column {
                anchors { left: nowIcon.right; leftMargin: 16; verticalCenter: parent.verticalCenter }
                spacing: 2
                Row {
                    spacing: 10
                    Text {
                        text: Weather.current ? page.temp(Weather.current.temperature) : ""
                        color: Theme.text
                        font.pixelSize: 30; font.bold: true
                    }
                    Text {
                        anchors.baseline: parent.children[0].baseline
                        text: Weather.current ? Weather.describe(Weather.current.code) : ""
                        color: Theme.text
                        font.pixelSize: 14
                    }
                }
                Text {
                    text: Weather.current ? "体感 " + page.temp(Weather.current.apparent) + " ・ 湿度 " + Weather.current.humidity
                                            + "% ・ 風 " + Weather.current.wind.toFixed(1) + " m/s" : ""
                    color: Theme.textDim
                    font.pixelSize: 11
                }
            }
            // Place (click to change)
            Rectangle {
                anchors { right: parent.right; top: parent.top; margins: 10 }
                width: Math.min(220, placeRow.implicitWidth + 16); height: 26; radius: 8
                color: placeMouse.containsMouse ? Theme.surfaceVariant : "transparent"
                Row {
                    id: placeRow
                    anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Icon { icon: Icons.mapPin; size: 13; color: Theme.textDim; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        width: Math.min(implicitWidth, 190)
                        text: Weather.place ? Weather.place.name : ""
                        color: Theme.textDim; font.pixelSize: 11
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                MouseArea { id: placeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: page.choosing = true }
            }
            Text {
                anchors { right: parent.right; bottom: parent.bottom; margins: 12 }
                text: Weather.loading ? "更新中…" : Weather.updatedAt.getTime() ? Qt.formatTime(Weather.updatedAt, "hh:mm") + " 更新" : ""
                color: Theme.textDim; font.pixelSize: 10
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: Weather.refresh() }
            }
        }

        // Next hours
        Rectangle {
            id: hours
            anchors { left: parent.left; right: parent.right; top: now.bottom; topMargin: 10 }
            height: 84
            radius: 12
            color: "transparent"
            border.color: Theme.outline
            visible: Weather.current !== null

            ListView {
                anchors { fill: parent; margins: 8 }
                orientation: ListView.Horizontal
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: Weather.hourly
                delegate: Column {
                    required property var modelData
                    required property int index
                    width: 44
                    spacing: 3
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: index === 0 ? "今" : modelData.hour + "時"
                        color: Theme.textDim; font.pixelSize: 10
                    }
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: Weather.icon(modelData.code, modelData.isDay)
                        size: 18
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: page.temp(modelData.temperature)
                        color: Theme.text; font.pixelSize: 12; font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.precipitation + "%"
                        color: modelData.precipitation >= 50 ? Theme.primary : Theme.textDim
                        font.pixelSize: 10
                    }
                }
                WheelHandler {
                    // Vertical wheel scrolls the strip sideways.
                    onWheel: e => parent.contentX = Math.max(0, Math.min(parent.contentWidth - parent.width, parent.contentX - e.angleDelta.y))
                }
            }
        }

        // Week
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: hours.bottom; topMargin: 10; bottom: parent.bottom }
            radius: 12
            color: "transparent"
            border.color: Theme.outline
            visible: Weather.current !== null

            // Temperature range of the week, for the bars.
            readonly property real lo: Weather.daily.length ? Math.min(...Weather.daily.map(d => d.min)) : 0
            readonly property real hi: Weather.daily.length ? Math.max(...Weather.daily.map(d => d.max)) : 1

            ListView {
                id: week
                anchors { fill: parent; margins: 8 }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: Weather.daily
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: week.width
                    height: Math.max(22, (week.height) / Math.max(1, Weather.daily.length))
                    Text {
                        id: day
                        x: 6; width: 54
                        anchors.verticalCenter: parent.verticalCenter
                        text: index === 0 ? "今日" : modelData.date.toLocaleDateString(Qt.locale("ja_JP"), "M/d (ddd)")
                        color: Theme.text; font.pixelSize: 11
                    }
                    Icon {
                        id: dayIcon
                        anchors { left: day.right; leftMargin: 6; verticalCenter: parent.verticalCenter }
                        icon: Weather.icon(modelData.code, true)
                        size: 16
                    }
                    Text {
                        id: rain
                        anchors { left: dayIcon.right; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        width: 32
                        text: modelData.precipitation + "%"
                        color: modelData.precipitation >= 50 ? Theme.primary : Theme.textDim
                        font.pixelSize: 10
                    }
                    Text {
                        id: minText
                        anchors { left: rain.right; leftMargin: 4; verticalCenter: parent.verticalCenter }
                        width: 30
                        horizontalAlignment: Text.AlignRight
                        text: page.temp(modelData.min)
                        color: Theme.textDim; font.pixelSize: 11
                    }
                    Item {
                        id: range
                        anchors { left: minText.right; leftMargin: 8; right: maxText.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        height: 5
                        readonly property real span: Math.max(1, week.parent.hi - week.parent.lo)
                        Rectangle { anchors.fill: parent; radius: 2.5; color: Theme.surfaceVariant }
                        Rectangle {
                            x: range.width * (modelData.min - week.parent.lo) / range.span
                            width: Math.max(4, range.width * (modelData.max - modelData.min) / range.span)
                            height: parent.height; radius: 2.5
                            color: Theme.primary
                        }
                    }
                    Text {
                        id: maxText
                        anchors { right: sunTimes.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        width: 30
                        text: page.temp(modelData.max)
                        color: Theme.text; font.pixelSize: 11; font.bold: true
                    }
                    Text {
                        id: sunTimes
                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        text: modelData.sunrise + " – " + modelData.sunset
                        color: Theme.textDim; font.pixelSize: 10
                    }
                }
            }
        }
    }
}
