pragma Singleton

// qmllint disable import
import Quickshell.Io
import Quickshell
import QtQuick

// qmllint enable import

Singleton {
    id: root
    property var panels: ({
            "appMenu": "AppMenu",
            "launchpad": "Launchpad",
            "layoutSwitcher": "LayoutSwitcher",
            "powerMenu": "PowerMenu",
            "autostart": "AutostartApps",
            "themeSwitcher": "ThemeSwitcher",
            "settingsUi": "SettingsUI",
            "network": "Menu_Network",
            "bluetooth": "Menu_Bluetooth",
            "tailscale": "Menu_Tailscale",
            "pomodoro": "Menu_Pomodoro"
        })
    property string activePanel

    Loader {
        id: panelLoader
        active: !!root.activePanel && root.activePanel != ""
        source: !!root.activePanel ? Quickshell.shellPath("panels/" + root.panels[root.activePanel] + ".qml") : ""
    }

    function setActivePanel(name: string): bool {
        if (panels[name].startsWith("Menu_"))
            return false;
        if (panels.hasOwnProperty(name)) {
            activePanel = name;
            return true;
        } else
            return false;
    }

    function toggleActivePanel(name: string): bool {
        if (panels[name].startsWith("Menu_"))
            return false;
        if (activePanel == name) {
            clearActivePanel();
            return true;
        } else {
            return setActivePanel(name);
        }
    }

    function openPanelAt(name: string, x: int, y: int, top = false, ignoreExclusion = false) {
        activePanel = name;
        let it = panelLoader.item;
        it.anchorLeft = true;
        it.anchorRight = false;
        it.anchorTop = top;
        it.anchorBottom = !top;

        it.marginLeft = x;
        it.marginTop = it.marginBottom = y;

        it.ignoreExclusion = ignoreExclusion;
    }

    function clearActivePanel() {
        activePanel = "";
    }

    IpcHandler {
        function toggle(panelName: string): bool {
            return root.toggleActivePanel(panelName);
        }

        function toggleLauncher() {
            return root.toggleActivePanel((Globals.currLayout.useLaunchpad ?? false) ? "launchpad" : "appMenu");
        }

        function openPanelAt(name: string, x: int, y: int, top: bool, ignoreExclusion: bool) {
            root.openPanelAt(name, x, y, top ?? false, ignoreExclusion ?? false);
        }
        target: "panel"
    }
}
