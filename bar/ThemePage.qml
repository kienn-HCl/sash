// Pick a color preset. Each card shows the preset's main colors; the current one is outlined.
import QtQuick
import "../common"

Item {
    id: page

    GridView {
        anchors.fill: parent
        cellWidth: Math.floor(width / 2)
        cellHeight: 92
        interactive: false
        model: Theme.order

        delegate: Item {
            required property string modelData
            readonly property var preset: Theme.presets[modelData]
            readonly property bool current: Theme.current === modelData
            width: GridView.view.cellWidth
            height: GridView.view.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                radius: 10
                color: preset.background
                border.width: current ? 2 : 1
                border.color: current ? Theme.primary : Theme.outline

                Text {
                    x: 12; y: 10
                    text: preset.label
                    color: preset.text
                    font.pixelSize: Theme.fontNormal + 1
                    font.bold: true
                }
                Text {
                    anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 10 }
                    visible: current
                    text: "使用中"
                    color: preset.primary
                    font.pixelSize: Theme.fontSmall
                }

                // Swatches: surface, pill, primary, secondary, text
                Row {
                    x: 12
                    anchors { bottom: parent.bottom; bottomMargin: 12 }
                    spacing: 6
                    Repeater {
                        model: [preset.surface, preset.surfaceVariant, preset.primary, preset.secondary, preset.text]
                        Rectangle {
                            required property color modelData
                            width: 22; height: 22; radius: 11
                            color: modelData
                            border.color: preset.outline
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setTheme(modelData)
                }
            }
        }
    }
}
