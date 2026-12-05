import Quickshell
import Quickshell.Io
import QtQuick
import QtCore

QtObject {
    id: root

    property string primaryScreen: "DP-1"

    property int brightnessTimeout: 10
    property int lockTimeout: 930
    property int screenOffTimeout: 900
    property int suspendTimeout: 1800

    property list<string> _pinnedApps: []
    property string backgroundPath: Quickshell.env("HOME") + "/.local/share/wallpaper.jpg"

    property string _lastMode: "normal"
    property string mode: "normal"

    property string theme: Quickshell.shellPath("themes/theme1.json")

    property int pomodoroDefaultCountdown: 25 * 60
    property int pomodoroShortBreak: 5 * 60
    property int pomodoroLongBreak: 15 * 60
    property int pomodoroLongBreakOn: 4

    function getPrimaryScreen() {
        return Quickshell.screens.find(x => x.name == root.primaryScreen) || Quickshell.screens[Quickshell.screens.length - 1];
    }

    property var layouts: ({
            "normal": {
                "bars": [
                    {
                        "position": "bottom",
                        "leftModules": ["launcher", "workspaces", "currentWindow", "spacer", "windows"],
                        "rightModules": ["player", "spacer", "tray", "pomodoro", "volume", "spacer", "tailscale", "bluetooth", "network", "spacer", "battery", "spacer", "clock"]
                    }
                ]
            },
            "normalDock": {
                "extraModules": ["dock"],
                "useLaunchpad": true,
                "bars": [
                    {
                        "position": "top",
                        "leftModules": ["launcher", "workspaces", "currentWindow"],
                        "rightModules": ["player", "spacer", "tray", "pomodoro", "volume", "spacer", "tailscale", "network", "bluetooth", "spacer", "battery", "spacer", "clock"]
                    }
                ]
            },
            "smallBar": {
                "bars": [
                    {
                        "position": "bottom",
                        "width": 1000,
                        "leftModules": ["launcher", "workspaces", "windows"],
                        "rightModules": ["tray", "volume", "battery", "clock"]
                    }
                ]
            }
        })

    property var extraModules: ({
            "dock": "rootmodules/Dock.qml"
        })

    /*
	    */
}
