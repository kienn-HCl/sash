// Colors, sizes and the color presets. The chosen preset is saved to sash.json in the shell's
// data directory (Paths.state), so it survives restarts.
pragma Singleton
import QtQuick
import Winq

QtObject {
    id: theme

    // Color presets. Roles:
    //   background      the bar
    //   surface         panels and popups
    //   surfaceVariant  pills, cards and hover inside them
    //   outline         borders
    //   text / textDim  normal and secondary text
    //   primary         the active thing (current workspace, today, toggles that are on)
    //   secondary       other highlights (workspace numbers, weekend headers)
    //   onPrimary / onSecondary  text drawn on those colors
    //   danger          warnings (low battery)
    // Several presets follow well-known palettes (Everforest, Tokyo Night, Nord, Gruvbox, all MIT).
    readonly property var presets: ({
        dark: {
            label: "ダーク",
            background: "#262626", surface: "#2c2c2c", surfaceVariant: "#3a3a3a", outline: "#474747",
            text: "#e8e8e8", textDim: "#9a9a9a",
            primary: "#5fbfae", onPrimary: "#10302a", secondary: "#7aa6ef", onSecondary: "#0f1d33",
            danger: "#f28b82"
        },
        cafe: {
            label: "カフェオレ",
            background: "#e8dccb", surface: "#f1e7d9", surfaceVariant: "#dccab3", outline: "#c6ae92",
            text: "#4b3b2d", textDim: "#6f5a46",
            primary: "#9c6b47", onPrimary: "#fff7ee", secondary: "#66764f", onSecondary: "#f6f8f1",
            danger: "#c0504d"
        },
        forest: {
            label: "フォレスト",
            background: "#2d353b", surface: "#343f44", surfaceVariant: "#3d484d", outline: "#475258",
            text: "#d3c6aa", textDim: "#859289",
            primary: "#a7c080", onPrimary: "#2d353b", secondary: "#7fbbb3", onSecondary: "#2d353b",
            danger: "#e67e80"
        },
        night: {
            label: "ナイト",
            background: "#1a1b26", surface: "#1f2335", surfaceVariant: "#292e42", outline: "#3b4261",
            text: "#c0caf5", textDim: "#6b7394",
            primary: "#7aa2f7", onPrimary: "#16161e", secondary: "#bb9af7", onSecondary: "#16161e",
            danger: "#f7768e"
        },
        nord: {
            label: "ノルド",
            background: "#2e3440", surface: "#3b4252", surfaceVariant: "#434c5e", outline: "#4c566a",
            text: "#eceff4", textDim: "#9aa3b5",
            primary: "#88c0d0", onPrimary: "#2e3440", secondary: "#81a1c1", onSecondary: "#2e3440",
            danger: "#bf616a"
        },
        gruvbox: {
            label: "グルーヴボックス",
            background: "#282828", surface: "#32302f", surfaceVariant: "#3c3836", outline: "#504945",
            text: "#ebdbb2", textDim: "#a89984",
            primary: "#fabd2f", onPrimary: "#282828", secondary: "#83a598", onSecondary: "#282828",
            danger: "#fb4934"
        }
    })
    readonly property var order: ["dark", "cafe", "forest", "night", "nord", "gruvbox"]

    property FileView store: FileView { path: "sash.json" }
    readonly property string current: store.json && presets[store.json.theme] ? store.json.theme : "dark"
    readonly property var p: presets[current]

    function setTheme(name) {
        if (presets[name])
            store.writeJson(Object.assign({}, store.json || {}, { theme: name }))
    }
    function nextTheme() {
        setTheme(order[(order.indexOf(current) + 1) % order.length])
    }

    // Current colors
    readonly property color background: p.background
    readonly property color surface: p.surface
    readonly property color surfaceVariant: p.surfaceVariant
    readonly property color outline: p.outline
    readonly property color text: p.text
    readonly property color textDim: p.textDim
    readonly property color primary: p.primary
    readonly property color onPrimary: p.onPrimary
    readonly property color secondary: p.secondary
    readonly property color onSecondary: p.onSecondary
    readonly property color danger: p.danger

    // Names used by the launcher
    readonly property color surfaceBorder: outline
    readonly property color highlight: surfaceVariant
    readonly property color match: primary
    readonly property color dimScreen: "#66000000"

    // Sizes
    readonly property int barWidth: 40
    readonly property int barMargin: 6       // gap between the bar and the screen edges (0: flush)
    readonly property int attachRadius: 14   // the curves where a panel joins the bar
    readonly property int iconSize: 18
    readonly property int radius: 12
    readonly property int fontSmall: 11
    readonly property int fontNormal: 12
    readonly property int fontLarge: 20
}
