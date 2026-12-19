pragma ComponentBehavior: Bound
// qmllint disable import
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Widgets
import QtQuick
import qs.core

// qmllint enable import

Panel {
    implicitWidth: 400
    implicitHeight: 500

    Column {
        id: root
        readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
        anchors.fill: parent

        Row {
            anchors.leftMargin: 10
            anchors.left: parent.left
            NText {
                text: root.adapter.enabled ? "Enabled" : "Disabled"
                anchors.verticalCenter: parent.verticalCenter
            }
            NSwitch {
                id: btn1
                isSwitched: root.adapter.enabled

                onIsSwitchedChanged: {
                    if (root.adapter.state == BluetoothAdapterState.Blocked)
                        Quickshell.execDetached(["rfkill", "unblock", "bluetooth"]);
                    root.adapter.enabled = isSwitched;
                }
            }
        }
        ListView {
            id: lv
            width: parent.width - 10
            height: parent.height - btn1.height
            anchors.leftMargin: 5
            anchors.left: parent.left
            model: ScriptModel {
                values: root.adapter.devices.values.filter(x => x.deviceName && x.deviceName != "").sort((a, b) => a.paired && !b.paired ? -1 : (a.paired && b.paired ? 0 : 1))
            }
            clip: true
            spacing: 5
            delegate: Rectangle {
                required property var modelData
                required property var index

                width: lv.width
                height: 30
                radius: 10
                color: lv.currentIndex == index ? Globals.theme.active_item : Globals.theme.inactive_item
                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 5
                    anchors.rightMargin: 5
                    Rectangle {
                        id: icon1
                        width: children[0].width + 2.5
                        height: children[0].height + 2.5
                        radius: height / 2
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        color: Globals.theme.bgcol
                        IconImage {
                            anchors.centerIn: parent
                            source: Quickshell.iconPath(modelData.icon, true)
                            implicitSize: 20
                        }
                    }
                    QButton {
                        id: icon2
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: icon1.right
                        height: 25
                        width: 25
                        sidePad: 2.5
                        anchors.leftMargin: 5
                        bgcolor: modelData.paired ? Globals.theme.accent : Globals.theme.bgcol

                        icon: Quickshell.iconPath("link", true)
                        onClicked: {
                            if (modelData.paired)
                                modelData.forget();
                            else
                                modelData.pair();
                        }
                    }
                    NText {
                        width: Math.min(implicitWidth, parent.width - icon1.width - icon2.width - row1.implicitWidth - 15)
                        elide: Text.ElideRight
                        anchors.left: icon2.right
                        anchors.leftMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.deviceName
                    }
                    Row {
                        id: row1
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        QButton {
                            id: btn2
                            bgcolor: hovered ? Globals.theme.button_bg_hover : Globals.theme.button_bg_down
                            icon: Quickshell.iconPath(modelData.state == BluetoothDeviceState.Connected ? "network-bluetooth-symbolic" : "network-bluetooth-inactive-symbolic", true)
                            iconSize: 15
                            onClicked: modelData.connected = !modelData.connected
                        }
                    }
                }
            }
        }
    }
}
