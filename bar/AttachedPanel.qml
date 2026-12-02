// A popup that grows out of the bar's right edge: the bar's color, a square joint with concave
// curves above and below it, and rounded outer corners, so bar and popup read as one shape.
// Anchor it to an item spanning the bar's width; content goes inside, sized panelWidth x panelHeight.
import QtQuick
import QtQuick.Shapes
import Winq
import "../common"

PopupWindow {
    id: panel

    property Item anchorItem
    // Where the joint may go: the straight part of the bar's edge (see Bar.qml).
    property Item boundsItem
    property int panelWidth: 300
    property int panelHeight: 200
    readonly property int joint: Theme.attachRadius
    property int corner: 16
    // While true, losing the focus does not close the panel (e.g. an app menu opened from it).
    property bool keepOpen: false
    default property alias content: body.data

    anchor.item: anchorItem
    anchor.edges: Edges.Right
    anchor.gravity: Edges.Right
    anchor.margin: 0
    anchor.bounds: boundsItem
    // Room above and below the panel for the concave curves.
    implicitWidth: panelWidth
    implicitHeight: panelHeight + 2 * joint
    grabFocus: true
    color: "transparent"
    onDismissed: if (!keepOpen) visible = false

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.background
            strokeColor: "transparent"
            startX: 0; startY: 0
            // concave curve from the bar's edge into the panel's top edge
            PathArc { x: panel.joint; y: panel.joint; radiusX: panel.joint; radiusY: panel.joint; direction: PathArc.Counterclockwise }
            PathLine { x: panel.panelWidth - panel.corner; y: panel.joint }
            PathArc { x: panel.panelWidth; y: panel.joint + panel.corner; radiusX: panel.corner; radiusY: panel.corner }
            PathLine { x: panel.panelWidth; y: panel.joint + panel.panelHeight - panel.corner }
            PathArc { x: panel.panelWidth - panel.corner; y: panel.joint + panel.panelHeight; radiusX: panel.corner; radiusY: panel.corner }
            PathLine { x: panel.joint; y: panel.joint + panel.panelHeight }
            // concave curve from the panel's bottom edge back into the bar's edge
            PathArc { x: 0; y: 2 * panel.joint + panel.panelHeight; radiusX: panel.joint; radiusY: panel.joint; direction: PathArc.Counterclockwise }
            PathLine { x: 0; y: 0 }
        }
    }

    Item {
        id: body
        y: panel.joint
        width: panel.panelWidth
        height: panel.panelHeight
    }
}
