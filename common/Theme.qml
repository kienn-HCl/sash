// Colors, sizes and layout switches shared by every part of sash. Change the look here.
pragma Singleton
import QtQuick
import Winq.Services.SystemTheme

QtObject {
    // Layout
    readonly property bool barVertical: true           // false: bar along the top edge
    readonly property int barThickness: barVertical ? 48 : 32

    // Colors
    readonly property color barBackground: "#e61e1e2e"
    readonly property color surface: "#f01e1e2e"        // popups and the launcher box
    readonly property color surfaceBorder: "#45475a"
    readonly property color highlight: "#313244"
    readonly property color text: "#cdd6f4"
    readonly property color textDim: "#7f849c"
    readonly property color textMuted: "#a6adc8"
    readonly property color accent: SystemTheme.accent  // follows the Windows accent color
    readonly property color match: "#89b4fa"            // matched characters in the launcher
    readonly property color danger: "#f38ba8"
    readonly property color dimScreen: "#66000000"      // behind the launcher

    // Text
    readonly property int fontSmall: 11
    readonly property int fontNormal: 12
    readonly property int fontLarge: 20
}
