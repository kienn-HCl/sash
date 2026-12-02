// One icon from Icons, e.g. Icon { icon: Icons.cpu }.
import QtQuick

Text {
    property string icon
    property int size: Theme.iconSize

    text: icon
    font.family: Icons.family
    font.pixelSize: size
    color: Theme.text
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
