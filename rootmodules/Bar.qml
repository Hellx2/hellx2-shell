pragma ComponentBehavior: Bound

// qmllint disable import
import Quickshell
import Quickshell.Wayland
import QtQuick
// qmllint enable import

import qs.core

Panel { //qmllint disable uncreatable-type
    id: root
    property list<string> leftModules
    property list<string> rightModules

    property bool fillWidth: true
    property bool topOfScreen: false
    
    ignoreExclusion: false
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.layer: PanelManager.activePanel == "appMenu" ? WlrLayer.Overlay : WlrLayer.Top

    anchorLeft: fillWidth
    anchorRight: fillWidth
    anchorTop: topOfScreen
    anchorBottom: !topOfScreen

    marginBottom: 10
    marginTop: 10
    implicitHeight: 40

    component BarWidget : Loader {
        required property var modelData
        source: {
            let x = Globals.components[typeof modelData === "string" ? modelData : modelData["type"]];
            return x == "" ? "" : Quickshell.shellPath("barWidgets/" + x + ".qml");
        }
        Component.onCompleted: {
            if (typeof modelData != "string") {
                for (let i of Object.entries(modelData.props))
                if (item.hasOwnProperty(i[0]))
                item[i[0]] = i[1];
            }
            this.anchors.verticalCenter = parent.verticalCenter;
        }
    }


    Row {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Repeater {
            model: root.leftModules
            BarWidget {}
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        anchors.right: parent.right
        anchors.rightMargin: 10

        Repeater {
            model: root.rightModules
            BarWidget {}
        }
    }
}
