//@ pragma UseQApplication
// (UseQApplication é necessário para os menus dos ícones da bandeja)

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services
import qs.taskbar
import qs.startmenu
import qs.notifications
import qs.desktop

ShellRoot {
    id: shell

    Variants {
        model: Config.enableWallpaper ? Quickshell.screens : []
        delegate: Component {
            Wallpaper {}
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Taskbar {
                startMenuOpen: startMenu.visible && startMenu.screen === modelData
                onStartRequested: s => startMenu.toggleOn(s)
            }
        }
    }

    StartMenu {
        id: startMenu
    }

    Notifications {}

    // qs -c win7 ipc call startmenu toggle
    IpcHandler {
        target: "startmenu"
        function toggle(): void {
            startMenu.toggleOn(Niri.focusedScreen());
        }
    }

    // qs -c win7 ipc call desktop toggle
    IpcHandler {
        target: "desktop"
        function toggle(): void {
            Niri.toggleDesktop();
        }
    }

    // qs -c win7 ipc call keyboard toggle  (usado pelo atalho Mod+Alt+J)
    IpcHandler {
        target: "keyboard"
        function toggle(): void {
            Keyboard.toggle();
        }
    }
}
