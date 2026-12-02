// Month view with today highlighted, and an (empty) agenda for the day.
import QtQuick
import QtQuick.Controls.Basic
import Winq
import "../common"

Item {
    id: page
    property bool active
    readonly property var locale: Qt.locale("en_US")

    SystemClock { id: clock; precision: SystemClock.Minutes }
    property int month: clock.date.getMonth()
    property int year: clock.date.getFullYear()
    // Back to the current month whenever the panel opens.
    onActiveChanged: if (active) { month = clock.date.getMonth(); year = clock.date.getFullYear() }

    function shift(delta) {
        const d = new Date(year, month + delta, 1)
        month = d.getMonth()
        year = d.getFullYear()
    }

    Rectangle {
        id: calendarCard
        width: 300; height: parent.height
        radius: 10
        color: "transparent"
        border.color: Theme.outline

        Text {
            x: 14; y: 12
            text: clock.date.toLocaleDateString(page.locale, "dddd, MM/dd/yyyy")
            color: Theme.secondary
            font.pixelSize: Theme.fontNormal + 1
        }

        Item {
            id: nav
            x: 14; y: 40
            width: parent.width - 28; height: 32
            Icon {
                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                icon: Icons.caretLeft; size: 16
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: page.shift(-1) }
            }
            Text {
                anchors.centerIn: parent
                text: page.locale.standaloneMonthName(page.month) + " " + page.year
                color: Theme.text
                font.pixelSize: 18
                font.bold: true
            }
            Icon {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                icon: Icons.caretRight; size: 16
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: page.shift(1) }
            }
        }

        DayOfWeekRow {
            id: weekdays
            x: 10; y: nav.y + nav.height + 6
            width: parent.width - 20
            locale: page.locale
            delegate: Text {
                required property var model
                text: model.shortName
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSmall
                color: model.day === Locale.Sunday || model.day === Locale.Saturday ? Theme.secondary : Theme.textDim
            }
        }

        MonthGrid {
            x: 10; y: weekdays.y + weekdays.height + 4
            width: parent.width - 20
            height: parent.height - y - 10
            month: page.month
            year: page.year
            locale: page.locale
            delegate: Item {
                required property var model
                Rectangle {
                    anchors.centerIn: parent
                    width: 28; height: 26; radius: 6
                    color: Theme.primary
                    visible: model.today
                }
                Text {
                    anchors.centerIn: parent
                    text: model.day
                    font.pixelSize: Theme.fontNormal + 1
                    font.bold: model.month === page.month && !model.today
                    color: model.today ? Theme.onPrimary : model.month === page.month ? Theme.text : Theme.outline
                }
            }
        }
    }

    Rectangle {
        anchors { left: calendarCard.right; leftMargin: 10; right: parent.right; top: parent.top; bottom: parent.bottom }
        radius: 10
        color: "transparent"
        border.color: Theme.outline

        Column {
            x: 12; y: 12
            width: parent.width - 24
            spacing: 14
            Text {
                width: parent.width
                text: clock.date.toLocaleDateString(page.locale, "dddd  d MMMM")
                color: Theme.text
                font.pixelSize: Theme.fontNormal + 1
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                text: "予定はありません。"
                color: Theme.textDim
                font.pixelSize: Theme.fontNormal
            }
        }
    }
}
