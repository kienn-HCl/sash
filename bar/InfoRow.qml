// "label   value" line for detail cards.
import QtQuick
import "../common"

Item {
    property string label
    property string value
    implicitHeight: 20
    visible: value !== ""
    Text {
        id: l
        text: parent.label
        color: Theme.textDim
        font.pixelSize: 12
        anchors.verticalCenter: parent.verticalCenter
    }
    Text {
        anchors { left: l.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
        horizontalAlignment: Text.AlignRight
        text: parent.value
        color: Theme.text
        font.pixelSize: 12
        elide: Text.ElideMiddle
    }
}
