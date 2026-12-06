pragma ComponentBehavior: Bound
// qmllint disable import
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
// qmllint enable import
import qs.core

Scope {
    id: root
    property bool running: true
    component Monitor: IdleMonitor {
        required property list<string> timeoutCmd
        property list<string> resumeCmd: []
        enabled: root.running
        onIsIdleChanged: {
            if (isIdle)
                Quickshell.execDetached(timeoutCmd);
            else if (resumeCmd != [])
                Quickshell.execDetached(resumeCmd);
        }
    }

    IpcHandler {
        target: "idle"
        function toggle() {
            root.running = !root.running;
        }
        function disable() {
            root.running = false;
        }
        function enable() {
            root.running = true;
        }
    }

    Monitor {
        timeout: Globals.settings.brightnessTimeout
        timeoutCmd: ['brightnessctl', '-s', 'set', '10']
        resumeCmd: ['brightnessctl', '-r']
    }

    Monitor {
        timeout: Globals.settings.brightnessTimeout
        timeoutCmd: ['brightnessctl', '-sd', 'rgb:kbd_backlight', 'set', '0']
        resumeCmd: ['brightnessctl', '-rd', 'rgb:kbd_backlight']
    }

    Monitor {
        timeout: Globals.settings.lockTimeout
        timeoutCmd: ['loginctl', 'lock-session']
    }

    Monitor {
        timeout: Globals.settings.screenOffTimeout
        timeoutCmd: ['niri', 'msg', 'action', 'power-off-monitors']
        resumeCmd: ['sh', '-c', 'niri msg action power-on-monitors && brightnessctl -r']
    }

    Monitor {
        timeout: Globals.settings.suspendTimeout
        timeoutCmd: ['systemctl', 'suspend']
    }
}
