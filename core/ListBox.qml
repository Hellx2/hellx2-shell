pragma ComponentBehavior: Bound
import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

ListView {
    id: root
    property int bgradius: 10
    property int iconSize: 20
    property int fontSize: 13
    spacing: 5

    property var defaultIcon: ""

    signal btnClick(data: string)

    layer.enabled: true
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: root.width
            height: root.height
            radius: root.bgradius
        }
    }

    keyNavigationEnabled: true

    delegate: QButton {
        id: nbtn
        clip: false
        animateWidth: false
        required property var modelData
        required property var index
        bgradius: 5
        onClicked: root.currentIndex = index
        onDoubleClicked: {
            console.warn(JSON.stringify(modelData));
            root.btnClick(JSON.stringify(modelData.data));
        }

        width: root.width
        fontSize: root.fontSize
        rowSpacing: iconSize / 4
        iconSize: root.iconSize
        icon: Quickshell.iconPath(nbtn.modelData?.icon || root.defaultIcon, true)
        textFormat: Text.StyledText
        content: `${nbtn.modelData?.text} <i>${(nbtn.modelData?.subtext ?? "") != "" ? `(${nbtn.modelData?.subtext})` : ""}</i>`
        bgcolor: ListView.isCurrentItem ? Globals.theme.accent : (hovered ? Globals.theme.button_bg_hover : Globals.theme.button_bg)
    }
}
