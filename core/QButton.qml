pragma ComponentBehavior: Bound
// qmllint disable import
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets

// qmllint enable import

MouseArea {
    id: root

    clip: true
    hoverEnabled: true

    property int shapeWidth: 20
    property int shapeHeight: 20

    property double rowSpacing: 5

    property string content
    property string icon
    property var shapeData: []
    property alias contentItem: txt1
    property alias iconItem: iconimg
    property alias rowItem: row1

    property bool animateWidth: true

    property int txtMaxWidth: 200
    property int iconSize: 20
    property var textFormat: Text.PlainText

    property bool txtVisible: !!content && content != ""
    property bool shapeVisible: shapeData.length > 0
    property bool iconVisible: !!icon && icon.trim().length > 0

    property double sidePad: 5
    property double textPad: 0
    property double bgradius: height / 2

    property color bgcolor: containsPress ? Globals.theme.button_bg_down : (containsMouse ? Globals.theme.button_bg_hover : Globals.theme.button_bg)
    property color fgcolor: Globals.theme.text_fg

    property int fontSize: Globals.theme.text_size
    property bool bold: false
    property var elide: Text.ElideRight

    property alias hovered: root.containsMouse

    width: (txtVisible ? txt1.width + rowSpacing : 0) + (shapeVisible ? 20 + rowSpacing : 0) + (iconVisible ? iconSize + rowSpacing : 0) + sidePad * 2 - rowSpacing
    height: iconSize + 10

    Rectangle {
        anchors.fill: parent
        color: root.bgcolor
        radius: root.bgradius
    }

    Row {
        id: row1
        anchors.leftMargin: root.sidePad
        anchors.rightMargin: root.sidePad
        spacing: root.rowSpacing
        anchors.fill: parent
        Loader {
            active: root.shapeVisible
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: Shape {
                layer.enabled: true
                layer.samples: 5
                width: root.shapeWidth
                height: root.shapeHeight
                data: root.shapeData
            }
        }
        IconImage {
            id: iconimg
            source: root.icon ?? ""
            visible: root.iconVisible
            implicitSize: root.iconSize
            anchors.verticalCenter: parent.verticalCenter
        }
        NText {
            id: txt1
            textFormat: root.textFormat
            width: Math.min(implicitWidth, root.txtMaxWidth)
            visible: root.txtVisible
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: root.textPad
            rightPadding: root.textPad
            fontSize: root.fontSize
            text: root.content
            color: root.fgcolor
            bold: root.bold
            elide: root.elide
        }
    }

    Behavior on width {
        enabled: root.animateWidth
        SmoothedAnimation {
            duration: 200
        }
    }
}
