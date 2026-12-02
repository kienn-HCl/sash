// An on/off switch in the theme colors.
import QtQuick
import "../common"

Rectangle {
    id: toggle
    property bool checked: false
    signal toggled()

    width: 40; height: 22; radius: 11
    color: checked ? Theme.primary : Theme.surfaceVariant
    border.color: checked ? Theme.primary : Theme.outline
    Behavior on color { ColorAnimation { duration: 120 } }

    Rectangle {
        width: 16; height: 16; radius: 8
        anchors.verticalCenter: parent.verticalCenter
        x: toggle.checked ? parent.width - width - 3 : 3
        color: toggle.checked ? Theme.onPrimary : Theme.textDim
        Behavior on x { NumberAnimation { duration: 120 } }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: toggle.toggled() }
}
