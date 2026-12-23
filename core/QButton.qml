pragma ComponentBehavior: Bound
// qmllint disable import
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets

// qmllint enable import

MouseArea {
    id: root

    hoverEnabled: true

    property int shapeWidth: 20
    property int shapeHeight: 20

    property double rowSpacing: 5

    property string content
    property string icon
    property var shapeData: []
    property alias contentItem: txt1
    property alias iconItem: iconimg
    property alias imgItem: img
    property alias rowItem: row1
    property bool useImage: false

    property bool animateWidth: true

    property int txtMaxWidth: 200
    property int iconSize: 20
    property var textFormat: Text.PlainText

    property bool txtVisible: !!content && content != ""
    property bool shapeVisible: shapeData.length > 0
    property bool iconVisible: !!icon && icon.trim().length > 0

    property double sidePad: 5
    property double textPad: 0
    property double vertPad: 5
    property double bgradius: height / 2

    property color bgcolor: containsPress ? Globals.theme.button_bg_down : (containsMouse ? Globals.theme.button_bg_hover : Globals.theme.button_bg)
    property color fgcolor: Globals.theme.text_fg

    property int fontSize: Globals.theme.text_size
    property bool bold: false
    property var elide: Text.ElideRight

    property alias hovered: root.containsMouse

    width: (txtVisible ? txt1.width : 0) + (shapeVisible ? 20 : 0) + (iconVisible ? iconSize : 0) + sidePad * 2 + rowSpacing * (txtVisible + shapeVisible + iconVisible - 1)
    height: iconSize + vertPad * 2

    Rectangle {
        anchors.fill: parent
        color: root.bgcolor
        radius: root.bgradius
    }

    Row {
        id: row1
        anchors.leftMargin: root.sidePad
        anchors.rightMargin: root.sidePad
        anchors.topMargin: root.vertPad
        anchors.bottomMargin: root.vertPad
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
        Loader {
            id: iconimg
            active: root.iconVisible && !root.useImage
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: IconImage {
                source: root.icon ?? ""
                implicitSize: root.iconSize
            }
        }
        Loader {
            id: img
            active: root.iconVisible && root.useImage
            anchors.verticalCenter: parent.verticalCenter

            sourceComponent: Image {
                source: root.icon ?? ""
                width: root.iconSize
                height: root.iconSize
            }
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
