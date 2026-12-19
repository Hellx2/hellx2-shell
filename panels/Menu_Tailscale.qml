pragma ComponentBehavior: Bound

// qmllint disable import
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
// qmllint enable import
import qs.core

Panel {
    id: mainwin
    implicitWidth: 400
    implicitHeight: 500
    Process {
        id: tailscaleDevicesProc
        running: false
        command: ["tailscale", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: mainwin.status = JSON.parse(this.text)
        }
    }

    Timer {
        running: Globals.state.tailscaleOn
        repeat: true
        interval: 30000
        triggeredOnStart: true
        onTriggered: tailscaleDevicesProc.running = true
    }

    property var status: ({})

    Column {
        anchors.fill: parent
        spacing: 5
        Item {
            height: 25
            width: parent.width
            NText {
                text: "Tailscale"
                anchors.horizontalCenter: parent.horizontalCenter
                font {
                    pixelSize: 18
                    family: "Red Hat Display"
                    underline: true
                }
            }
            NSwitch {
                id: switch1
                anchors.right: parent.right
                isSwitched: Globals.state.tailscaleOn
                onIsSwitchedChanged: {
                    Quickshell.execDetached(["tailscale", isSwitched ? "up" : "down"]);
                    Globals.state.tailscaleOn = isSwitched;
                }
            }
        }
        NText {
            text: "Users"
            anchors.horizontalCenter: parent.horizontalCenter
            font {
                pixelSize: 16
                family: "Red Hat Display"
                underline: true
            }
        }
        Rectangle {
            height: 200
            width: parent.width - 20
            anchors.horizontalCenter: parent.horizontalCenter
            radius: 15
            color: Globals.theme.dark ? Qt.lighter(Globals.theme.bgcol) : Qt.darker(Globals.theme.bgcol)
            border {
                width: 1
                color: Globals.theme.dark ? Qt.lighter(color) : Qt.darker(color)
            }
            ListView {
                id: lv1
                anchors.fill: parent
                anchors.margins: 1
                visible: Globals.state.tailscaleOn
                clip: true
                spacing: 5
                model: !!mainwin.status?.User && Object.values(mainwin.status?.User).filter(x => x.LoginName != "tagged-devices") || []
                delegate: Rectangle {
                    id: lv1rc
                    required property var modelData
                    width: lv1.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 30
                    color: Globals.theme.active_item
                    radius: height / 2
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 5
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width / 3 - 5
                        IconImage {
                            anchors.verticalCenter: parent.verticalCenter
                            source: lv1rc.modelData.ProfilePicURL || ""
                            implicitSize: 20
                        }
                        NText {
                            width: parent.width - 25
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            //text: `${modelData.HostName} [${modelData.OS}] ${modelData.Active ? "" : "in"}active o${modelData.Online ? "n" : "ff"}line`
                            text: lv1rc.modelData.DisplayName
                            bold: true
                        }
                    }

                    NText {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.rightMargin: 5
                        anchors.right: parent.right
                        width: parent.width * 2 / 3 - 10
                        elide: Text.ElideRight
                        text: lv1rc.modelData.LoginName
                    }
                }
            }
        }
        NText {
            text: "Devices"
            anchors.horizontalCenter: parent.horizontalCenter
            font {
                pixelSize: 16
                family: "Red Hat Display"
                underline: true
            }
        }
        Rectangle {
            height: 200
            width: parent.width - 20
            anchors.horizontalCenter: parent.horizontalCenter
            radius: 15
            color: Globals.theme.dark ? Qt.lighter(Globals.theme.bgcol) : Qt.darker(Globals.theme.bgcol)
            border {
                width: 1
                color: Globals.theme.dark ? Qt.lighter(color) : Qt.darker(color)
            }
            ListView {
                id: lv
                anchors.fill: parent
                anchors.margins: 1
                visible: Globals.state.tailscaleOn
                clip: true
                spacing: 5
                model: ScriptModel {
                    values: !!mainwin.status?.Peer && Object.values(mainwin.status?.Peer).sort((a, b) => a.Active ? (b.Active ? 0 : -1) : 1) || []
                }
                delegate: Rectangle {
                    id: lvrc
                    required property var modelData
                    width: lv.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 30
                    color: Globals.theme.active_item
                    radius: height / 2
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 5
                        width: parent.width - rightrow.width - 15
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter
                        IconImage {
                            anchors.verticalCenter: parent.verticalCenter
                            source: Quickshell.iconPath(({
                                    "linux": "tux",
                                    "windows": "microsoft",
                                    "android": "distributor-logo-android"
                                })[lvrc.modelData.OS], true)
                            implicitSize: 20
                        }
                        NText {
                            anchors.verticalCenter: parent.verticalCenter
                            //text: `${modelData.HostName} [${modelData.OS}] ${modelData.Active ? "" : "in"}active o${modelData.Online ? "n" : "ff"}line`
                            text: lvrc.modelData.HostName
                        }
                    }
                    Row {
                        id: rightrow
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter
                        NText {
                            text: lvrc.modelData.TailscaleIPs[0]
                            anchors.verticalCenter: parent.verticalCenter
                            bold: true
                        }
                        Rectangle {
                            width: 25
                            height: 25
                            radius: height / 2
                            color: Globals.theme.bgcol

                            IconImage {
                                anchors.centerIn: parent
                                source: Quickshell.iconPath(lvrc.modelData.Online ? "network-wireless" : "network-disconnected")
                                implicitSize: 20
                            }
                        }
                    }
                }
            }
        }
    }
}
