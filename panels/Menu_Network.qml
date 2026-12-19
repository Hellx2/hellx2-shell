pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Networking
import QtQuick
import qs.core

Panel {
    id: root
    implicitHeight: 500
    implicitWidth: 400
    property var mainDevice: Networking.devices.values.find(x => x instanceof WifiDevice)

    Column {
        anchors.fill: parent
        anchors.margins: 5
        spacing: 5
        Rectangle {
            width: parent.width
            height: children[0].height
            color: Globals.theme.bgcol
            z: 5
            Row {
                id: toprow
                anchors.leftMargin: 5
                anchors.left: parent.left
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Networking.wifiEnabled ? "Enabled" : "Disabled"
                }
                NSwitch {
                    anchors.verticalCenter: parent.verticalCenter
                    isSwitched: Networking.wifiEnabled
                    onIsSwitchedChanged: {
                        Networking.wifiEnabled = this.isSwitched;
                    }
                }
            }
        }
        ListView {
            id: lv
            visible: Networking.wifiEnabled
            model: root.mainDevice.networks
            height: parent.height - toprow.height - 5
            width: parent.width
            spacing: 5

            delegate: Row {
                required property var modelData

                width: lv.width
                Rectangle {
                    height: 27.5
                    width: parent.width
                    radius: 10
                    color: modelData.connected ? Globals.theme.active_item : Globals.theme.inactive_item

                    Row {
                        height: parent.height
                        width: parent.width - rightrow.width - 10
                        anchors.left: parent.left
                        anchors.leftMargin: 5
                        spacing: 5
                        QButton {
                            id: icon1
                            anchors.verticalCenter: parent.verticalCenter
                            sidePad: 0
                            bgcolor: modelData.connected ? Globals.theme.accent : Globals.theme.bgcol
                            icon: Quickshell.iconPath("nm-signal-" + (Math.round(modelData.signalStrength * 4) * 25), true)
                            width: 20
                            height: 20
                            onClicked: {
                                if (modelData.connected)
                                    root.mainDevice.disconnect();
                                else
                                    modelData.connect();
                            }
                        }
                        NText {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - icon1.width - 5
                            elide: Text.ElideRight
                            text: modelData.name
                        }
                    }
                    Row {
                        id: rightrow
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        NText {
                            text: `(${Math.round(modelData.signalStrength * 100)}%)`
                        }
                    }
                }
            }
        }
    }
}
