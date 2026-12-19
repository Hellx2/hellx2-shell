import qs.core
import Quickshell

QButton {
    content: "᎒᎒᎒"
    width: 30
    fontSize: 17
    onClicked: PanelManager.openPanelAt("appMenu", 20, 20, QsWindow.window.anchors.top, false)
}
