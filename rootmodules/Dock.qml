pragma ComponentBehavior: Bound
// qmllint disable import
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
// qmllint enable import

import qs.core

// qmllint disable uncreatable-type
Panel {
    id: root
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.layer: WlrLayer.Top
    ignoreExclusion: false
    bgradius: height / 2
    margins.bottom: 10 // qmllint disable missing-property
    margins.top: 10 //qmllint disable missing-property
    anchors.bottom: true
    implicitWidth: (Globals.settings._pinnedApps.length + apps.values.length) * 62.5 + 10 + (spacer.visible ? 5 : 0)
    implicitHeight: 70
    visible: Globals.settings._pinnedApps.length + ToplevelManager.toplevels.values.length > 0
    screen: Globals.settings.getPrimaryScreen()

    ScriptModel {
        id: apps
        values: ToplevelManager.toplevels.values.filter(x => !Globals.settings._pinnedApps.includes(x.appId))
    }

    component WindowButton : MouseArea {
        id: ma1
        property bool isActivated
        property bool activityVisible: true
        property var appId
        property Component indicator
        required property var modelData
        height: root.height
        width: 62.5
        y: containsMouse ? -(12.5 / 2) : 0
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        Behavior on y {
            NumberAnimation {
                duration: 100
            }
        }
        Image {
            id: img1
            anchors.centerIn: parent
            width: ma1.containsMouse ? 62.5 : 50
            height: width
            opacity: ma1.isActivated ? 1.0 : (ma1.containsMouse ? 0.9 : 0.6)
            source: Quickshell.iconPath(DesktopEntries.byId(ma1.appId)?.icon, true)
            Behavior on width {
                NumberAnimation {
                    duration: 100
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: 100
                }
            }
            Loader {
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                sourceComponent: ma1.indicator
            }
        }
        Rectangle {
            visible: ma1.activityVisible
            anchors.top: img1.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: ma1.isActivated ? Globals.theme.accent : (ma1.containsMouse ? Globals.theme.extreme : "#888888")
            width: (ma1.isActivated ? 20 : 7.5) * (ma1.containsMouse ? 1.5 : 1)
            height: 4
            radius: height / 2
            Behavior on width {
                NumberAnimation {
                    duration: 100
                }
            }
        }
    }

    Row {
        id: winrow
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 5

        Repeater {
            model: Globals.settings._pinnedApps
            WindowButton {
                id: wbtn
                property int activeWin: windows.findIndex(x => x.activated)
                property var windows: ToplevelManager.toplevels.values.filter(x => x.appId == modelData)
                isActivated: activeWin != -1
                activityVisible: windows.length > 0
                appId: modelData
                indicator: Rectangle {
                    id: indicator
                    visible: wbtn.windows.length > 0
                    color: Globals.theme.accent
                    border {
                        color: Qt.lighter(indicator.color, 1.1)
                        width: 1
                    }
                    radius: height / 2
                    height: 16
                    width: children[0].text.length > 1 ? 24 : 16
                    NText {
                        fontSize: 12
                        font.family: "Noto Sans"
                        font.bold: true
                        anchors.centerIn: parent
                        text: wbtn.windows.length > 9 ? "9+" : `${wbtn.windows.length}`
                    }
                }
                onClicked: m => {
                    if (m.button & Qt.LeftButton) {
                        if (windows.length > 0) windows[activeWin + 1 == windows.length ? 0 : activeWin + 1].activate();
                        else Quickshell.execDetached(DesktopEntries.byId(modelData).command);
                    } else if (m.button & Qt.RightButton && windows.length > 0) windows[Math.max(activeWin, 0)].close();
                    else if (m.button & Qt.MiddleButton) {
                        Globals.settings._pinnedApps.splice(Globals.settings._pinnedApps.indexOf(modelData), 1);
                        Globals.writeSettings();
                    }
                }
            }
        }

        Shape {
            id: spacer
            width: 5
            visible: Globals.settings._pinnedApps.length > 0 && apps.values.length > 0
            height: root.height - 10
            anchors.verticalCenter: parent.verticalCenter
            data: ShapePath {
                strokeColor: Globals.theme.spacer
                startX: spacer.width / 2 - 0.5
                startY: spacer.height * 1 / 8
                PathLine {
                    x: spacer.width / 2 - 0.5
                    y: spacer.height * 7 / 8
                }
            }
        }

        Repeater {
            model: apps
            WindowButton {
                appId: modelData.appId
                isActivated: modelData.activated
                onClicked: m => {
                    if (m.button & Qt.LeftButton) modelData.activate();
                    else if (m.button & Qt.RightButton) modelData.close();
                    else {
                        Globals.settings._pinnedApps.push(modelData.appId);
                        Globals.writeSettings()
                    }
                }
            }
        }
    }
}
