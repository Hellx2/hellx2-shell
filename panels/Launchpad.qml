import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import qs.core

Panel {
    id: root
    fillScreen: true
    onVisibleChanged: mainInput.text = ""
    function run(entry) {
        let hist = JSON.parse(Globals.settings.history);
        hist[entry.id] = (hist[entry.id] ?? 0) + 1;
        Globals.setValue("history", JSON.stringify(hist));

        Quickshell.execDetached(entry.command);
        PanelManager.clearActivePanel();
    }

    Column {
        width: parent.width * 3 / 4
        height: parent.height
        anchors.centerIn: parent
        spacing: 30

        // NOTE: Using Rectangle here instead of having clipping on GridView to reduce workload in drawing, as
        // clipping requires far more resources than it may suggest.
        Rectangle {
            z: 5
            width: parent.width
            height: 125
            color: Globals.theme.bgcol
            Rectangle {
                id: topRow
                anchors.centerIn: parent
                height: 50
                width: parent.width / 4
                radius: height / 2
                color: Globals.theme.input_bg
                border {
                    width: 1
                    color: (Globals.theme.dark ? Qt.lighter : Qt.darker)(color)
                }
                Row {
                    anchors.leftMargin: 5
                    anchors.rightMargin: 5
                    spacing: 5
                    anchors.fill: parent
                    IconImage {
                        source: Quickshell.iconPath("edit-find", true)
                        implicitSize: 24
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    NInput {
                        id: mainInput
                        focus: true
                        font.bold: false
                        width: parent.width - 30
                        fontSize: 18
                        height: parent.height
                        Keys.onDownPressed: gv.moveCurrentIndexDown()
                        Keys.onUpPressed: gv.moveCurrentIndexUp()
                        Keys.onLeftPressed: gv.moveCurrentIndexLeft()
                        Keys.onRightPressed: gv.moveCurrentIndexRight()
                        Keys.onEscapePressed: {
                            text = "";
                            PanelManager.clearActivePanel();
                        }
                        font.family: "Red Hat Display"
                        bgcolor: "transparent"

                        onAccepted: root.run(gv.model.values[gv.currentIndex])
                    }
                }
            }
        }

        // TODO: Replace this scrollable grid-view with a multi-page StackView of Grids.
        GridView {
            id: gv
            cellWidth: width / 10
            cellHeight: cellWidth
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 10
            height: parent.height - 155

            model: ScriptModel {
                values: Globals.state.desktopEntries.filter(x => x.id.toLowerCase().includes(mainInput.text.toLowerCase()) || x.name.toLowerCase().includes(mainInput.text.toLowerCase()))
                onValuesChanged: gv.currentIndex = 0
            }
            keyNavigationEnabled: true
            delegate: Column {
                id: col
                required property var modelData
                required property var index
                width: GridView.view.cellWidth
                height: GridView.view.cellHeight
                QButton {
                    bgradius: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    bgcolor: col.GridView.isCurrentItem ? (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.active_item, hovered ? 1.8 : 1.5) : Globals.theme["button_bg" + (hovered ? "_hover" : "")]
                    onClicked: root.run(modelData)
                    useImage: true
                    icon: Quickshell.iconPath(modelData.icon, true)
                    iconSize: col.width / 2
                    vertPad: col.width / 8
                    sidePad: col.width / 8
                    animateWidth: false
                }
                NText {
                    text: modelData.name
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 100
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    fontSize: 16
                }
            }
        }
    }
}
