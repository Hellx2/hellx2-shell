import QtQuick
import Quickshell.WindowManager
import Quickshell

import qs.core

Rectangle {
    id: root
    color: Globals.theme.active_item
    width: ws.width + 10
    height: 20
    radius: height / 2
    anchors.verticalCenter: parent.verticalCenter

    Row {
        id: ws
        height: parent.height
        spacing: 3
        anchors.left: parent.left
        anchors.leftMargin: 8

        Repeater {
            model: ScriptModel {
                values: [...(WindowManager.screenProjection(QsWindow.window?.screen)?.windowsets ?? [])].sort((a, b) => a.name - b.name)
            }
            MouseArea {
                required property var modelData
                onClicked: modelData.activate()
                width: modelData.active ? 22 : 11
                height: parent.height
                Rectangle {
                    width: parent.width
                    color: modelData.active ? (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.accent, 1.4) : Globals.theme.extreme
                    radius: height / 2
                    y: parent.height / 2 - height / 2
                    height: 11

                    NText {
                        text: modelData.name
                        anchors.centerIn: parent
                        fontSize: 9
                        color: Globals.theme.bgcol
                    }
                }
            }
        }
        Text {
            text: " "
        }
    }
}
