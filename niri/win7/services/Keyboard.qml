pragma Singleton
import QtQuick
import Quickshell

// Estado compartilhado do IME (japonês on/off) — fonte única de verdade
// para o indicador do taskbar E para o atalho Mod+Alt+J (via IpcHandler).
// Padrão = desligado (fcitx off = modo "US" / XKB us-intl normal).
Singleton {
    id: root
    property bool japanese: false

    // Roda o toggle do sistema (liga/desliga fcitx+mozc) e inverte o estado.
    function toggle() {
        Quickshell.execDetached(["/home/joao/.config/niri/toggle-japanese.sh"]);
        root.japanese = !root.japanese;
    }
}
