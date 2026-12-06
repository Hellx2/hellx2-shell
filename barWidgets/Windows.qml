pragma ComponentBehavior: Bound
// qmllint disable import
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
// qmllint enable import

import qs.core

Row {
    id: root
    spacing: 5
    ScriptModel {
        id: apps
        values: ToplevelManager.toplevels.values.filter(x => !Globals.settings._pinnedApps.includes(x.appId))
    }
    ScriptModel {
        id: pinnedApps
        values: ToplevelManager.toplevels.values.filter(x => Globals.settings._pinnedApps.includes(x.appId))
    }

    Repeater {
        model: Globals.settings._pinnedApps
        MouseArea {
            id: btn
            required property var modelData
            property var windows: pinnedApps.values.filter(x => x.appId == modelData)
            property int activeWin: windows.findIndex(x => x.activated)
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            height: root.height - 2.5
            width: 25 + indicator.width + 5
            Rectangle {
                radius: height / 2
                anchors.fill: parent
                color: btn.activeWin != -1 ? Globals.theme.active_item : Globals.theme.inactive_item
            }
            onClicked: m => {
                if (m.button & Qt.LeftButton)
                    if (windows.length > 0)
                        windows[activeWin + 1 == windows.length ? 0 : activeWin + 1].activate();
                    else
                        Quickshell.execDetached(DesktopEntries.byId(modelData).command);
                else if (m.button & Qt.RightButton && windows.length > 0)
                    windows[Math.max(activeWin, 0)].close();
                else if (m.button & Qt.MiddleButton)
                    Globals.settings._pinnedApps.splice(Globals.settings._pinnedApps.indexOf(modelData), 1);
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 2.5
                spacing: 2.5
                Image {
                    source: Quickshell.iconPath(DesktopEntries.byId(btn.modelData)?.icon, true)
                    width: 20
                    height: 20
                    mipmap: true
                }
                Rectangle {
                    id: indicator
                    anchors.verticalCenter: parent.verticalCenter
                    color: btn.activeWin == -1 ? '#00b0aa' : '#12b0ff'
                    border {
                        color: Qt.lighter(color, 1.1)
                        width: 1
                    }
                    radius: height / 2
                    height: 14
                    width: children[0].text.length > 1 ? 21 : 14
                    NText {
                        fontSize: 11
                        font.family: "Noto Sans"
                        font.bold: true
                        anchors.centerIn: parent
                        text: btn.windows.length > 9 ? "9+" : `${btn.windows.length}`
                    }
                }
            }
        }
    }

    Shape {
        id: shp
        property color strokeColor: Globals.theme.spacer
        width: 5
        height: 30
        data: ShapePath {
            fillColor: "transparent"
            strokeColor: shp.strokeColor
            strokeWidth: 1.0
            startX: shp.width / 2
            startY: shp.height * 1 / 8
            PathLine {
                x: shp.width / 2
                y: shp.height * 7 / 8
            }
        }
    }

    Repeater {
        id: rep1
        model: apps
        MouseArea {
            id: rep1ma
            required property var modelData
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            width: 27.5
            height: 27.5
            Rectangle {
                radius: height / 2
                anchors.fill: parent
                color: Globals.theme[(rep1ma.modelData.activated ? "in" : "") + "active_item"]
            }
            onClicked: m => {
                if (m.button & Qt.LeftButton)
                    modelData.activate();
                else if (m.button & Qt.RightButton)
                    modelData.close();
                else if (m.button & Qt.MiddleButton) {
                    if (!Globals.settings._pinnedApps.includes(modelData.appId))
                        Globals.settings._pinnedApps.push(modelData.appId);
                }
            }

            Image {
                anchors.centerIn: parent
                source: Quickshell.iconPath(DesktopEntries.byId(rep1ma.modelData.appId)?.icon, true)
                width: 20
                height: 20
                sourceSize: Qt.size(20, 20)
            }
        }
    }
}
