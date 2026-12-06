import qs.core

QButton {
    content: "᎒᎒᎒"
    width: 30
    fontSize: 17
    onClicked: PanelManager.setActivePanel((Globals.currLayout.useLaunchpad ?? false) ? "launchpad" : "appMenu")
}
