pragma Singleton

// qmllint disable import
import Quickshell.Wayland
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
            "settingsUi": "SettingsUI"
        })
    property string activePanel

    property bool delaying: false

    Loader {
        active: !!root.activePanel && root.activePanel != ""
        source: !!root.activePanel ? Quickshell.shellPath("panels/" + root.panels[root.activePanel] + ".qml") : ""
    }

    // To prevent the toplevel event from triggering and immediately
    // closing the open panel whenever switching to a different panel.
    Timer {
        id: switchTimer
        interval: 100
        onTriggered: root.delaying = false
    }

    Connections {
        id: tlconn
        target: ToplevelManager
        enabled: !root.delaying
        function onActiveToplevelChanged() {
            if (ToplevelManager.activeToplevel != null)
                root.clearActivePanel();
        }
    }

    function setActivePanel(name: string): bool {
        if (panels.hasOwnProperty(name)) {
            delaying = true;
            activePanel = name;
            switchTimer.running = true;
            return true;
        } else
            return false;
    }

    function toggleActivePanel(name: string): bool {
        if (delaying)
            return false;
        if (activePanel == name) {
            clearActivePanel();
            return true;
        } else {
            return setActivePanel(name);
        }
    }

    function clearActivePanel() {
        activePanel = "";
    }

    IpcHandler {
        function toggle(panelName: string): bool {
            return root.toggleActivePanel(panelName);
        }

        function toggleLauncher() {
            PanelManager.toggleActivePanel((Globals.currLayout.useLaunchpad ?? false) ? "launchpad" : "appMenu");
        }
        target: "panel"
    }
}
