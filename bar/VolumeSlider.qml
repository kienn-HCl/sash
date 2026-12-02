// A volume slider in the theme colors (0..1). Emits moved(value) while dragging or wheeling;
// the owner writes it to the device, and `value` follows the device back.
import QtQuick
import QtQuick.Controls.Basic
import "../common"

Slider {
    id: slider
    from: 0; to: 1
    stepSize: 0.01
    implicitHeight: 20
    leftPadding: 8; rightPadding: 8
    property bool dimmed: false   // muted: grey track

    background: Item {
        x: slider.leftPadding
        width: slider.availableWidth
        height: slider.height
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width; height: 6; radius: 3
            color: Theme.surfaceVariant
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: slider.visualPosition * parent.width; height: 6; radius: 3
            color: slider.dimmed ? Theme.textDim : Theme.primary
        }
    }
    handle: Rectangle {
        x: slider.leftPadding + slider.visualPosition * slider.availableWidth - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: 8
        color: Theme.text
        border.color: Theme.background
        border.width: 2
    }

    // increase() / decrease() keep the owner's `value` binding (assigning it would break it).
    WheelHandler {
        enabled: slider.stepSize > 0   // not for the media seek bar
        onWheel: e => {
            for (let i = 0; i < 2; ++i)
                e.angleDelta.y > 0 ? slider.increase() : slider.decrease()
            slider.moved()
        }
    }
}
