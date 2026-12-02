// Phosphor Icons (regular, MIT; see fonts/LICENSE-Phosphor.txt) by name.
// To switch icon sets, replace the font and the code points below.
pragma Singleton
import QtQuick

QtObject {
    property FontLoader loader: FontLoader { source: "fonts/Phosphor.ttf" }
    readonly property string family: loader.name

    readonly property string cpu: ""
    readonly property string memory: ""
    readonly property string play: ""
    readonly property string pause: ""
    readonly property string next: ""
    readonly property string previous: ""
    readonly property string music: ""
    readonly property string coffee: ""
    readonly property string palette: ""
    readonly property string wifiHigh: ""
    readonly property string wifiMedium: ""
    readonly property string wifiLow: ""
    readonly property string wifiNone: ""
    readonly property string wifiOff: ""
    readonly property string network: ""
    readonly property string globe: ""
    readonly property string bluetooth: ""
    readonly property string bluetoothOff: ""
    readonly property string bluetoothConnected: ""
    readonly property string speakerHigh: ""
    readonly property string speakerLow: ""
    readonly property string speakerNone: ""
    readonly property string speakerMuted: ""
    readonly property string batteryFull: ""
    readonly property string batteryHigh: ""
    readonly property string batteryMedium: ""
    readonly property string batteryLow: ""
    readonly property string batteryEmpty: ""
    readonly property string batteryCharging: ""
    readonly property string search: ""
    readonly property string bell: ""
    readonly property string calendar: ""
    readonly property string caretLeft: ""
    readonly property string caretRight: ""
    readonly property string close: ""
    readonly property string home: ""
    readonly property string settings: ""
    readonly property string moon: ""
    readonly property string sun: ""
    readonly property string monitor: ""
    readonly property string power: ""
    readonly property string weather: ""
    readonly property string microphone: ""
    readonly property string microphoneOff: ""
}
