pragma Singleton
import QtQuick
import Quickshell

// ─────────────────────────────────────────────────────────────
//  Configuração do shell "win7". Edite à vontade e salve:
//  o Quickshell recarrega sozinho.
// ─────────────────────────────────────────────────────────────
Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property string userName: Quickshell.env("USER")

    // ── Aparência ────────────────────────────────────────────
    // Fator de escala da interface inteira. Use em monitores de
    // alta densidade (HiDPI) quando o niri NÃO aplicar `scale` por
    // output — ou para deixar tudo maior por preferência.
    // 1.0 = tamanho base; 1.25 / 1.5 / 2.0 ampliam uniformemente
    // barra, fontes, ícones, menus e popups. Dica: se o niri já
    // escala o output (output "..." { scale 2 }), mantenha 1.0.
    property real scale: 1.0

    // Dimensões "de projeto" (em pixels lógicos, antes da escala).
    readonly property int barHeight: 40
    // Altura real da barra na tela, já com a escala aplicada.
    readonly property int barHeightScaled: Math.round(barHeight * scale)
    // "Segoe UI" deixa mais fiel, se a fonte estiver instalada.
    readonly property string fontFamily: "Noto Sans"

    // ── Escala tipográfica ───────────────────────────────────
    // Tudo deriva de fontSize: mude só este número e a hierarquia
    // inteira de texto acompanha. Nos componentes, use os nomes
    // (fontBody, fontLarge, …) em vez de "Config.fontSize ± N".
    readonly property int fontSize:    12             // base (px) — o "knob"
    readonly property int fontGlyph:   fontSize - 3   //  9 — glifos/setas decorativas
    readonly property int fontCaption: fontSize - 2   // 10 — legendas / texto secundário
    readonly property int fontSmall:   fontSize - 1   // 11 — subtítulos
    readonly property int fontBody:    fontSize       // 12 — corpo (padrão do WText)
    readonly property int fontLabel:   fontSize + 1   // 13 — ênfase (itens de lista)
    readonly property int fontLarge:   fontSize + 2   // 14 — relógio
    readonly property int fontTitle:   fontSize + 3   // 15 — títulos (notificações)
    readonly property string locale: "pt_BR"      // datas do relógio/calendário

    // Pasta de ícones locais (win7/icons/), como URL file://. Centraliza o
    // prefixo usado pelo logo, pelos PNGs de volume e pela logo do WMP.
    readonly property string iconDir: {
        let d = Quickshell.shellDir;
        if (!d.startsWith("file://"))
            d = "file://" + d;
        return d + "/icons/";
    }

    // Logo personalizado — usado no botão Iniciar E na foto do usuário.
    // Arquivo em win7/icons/logo.jpg (relativo à pasta do config).
    readonly property string logoSource: iconDir + "logo.jpg"

    // Wallpaper: false se você usa swaybg/swww/etc.
    readonly property bool enableWallpaper: true
    // Caminho absoluto de uma imagem. Vazio = degradê azul padrão.
    readonly property string wallpaper: "/home/joao/Wallpaper/yotsubato2.png"

    // ── Barra de tarefas ─────────────────────────────────────
    // Use o app_id que aparece em `niri msg windows` (normalmente
    // igual ao nome do arquivo .desktop, sem ".desktop").
    readonly property var taskbarPinned: [
        "zen",
        "alacritty",
    ]

    // ── Menu Iniciar ─────────────────────────────────────────
    // IDs de .desktop fixados no topo do menu. Os que não existirem
    // no sistema são ignorados.
    readonly property var startMenuPinned: [
        "zen",
        "google-chrome",
        "alacritty",
        "steam",
        "discord"
    ]

    // Pastas do painel direito (nomes do xdg-user-dir)
    readonly property var places: [
        { label: "Documentos", xdg: "DOCUMENTS" },
        { label: "Imagens", xdg: "PICTURES" },
        { label: "Músicas", xdg: "MUSIC" },
        { label: "Vídeos", xdg: "VIDEOS" },
        { label: "Downloads", xdg: "DOWNLOAD" }
    ]

    // ── Comandos (sempre como lista de argumentos, sem shell) ─
    readonly property var computerCommand: ["xdg-open", "/"]
    // "Painel de Controle" abre este arquivo de configuração.
    readonly property var controlPanelCommand: ["xdg-open", Quickshell.shellDir + "/common/Config.qml"]
    readonly property var shutdownCommand: ["systemctl", "poweroff"]
    readonly property var rebootCommand: ["systemctl", "reboot"]
    readonly property var suspendCommand: ["systemctl", "suspend"]
    // Precisa de um bloqueador escutando (ex.: swayidle + swaylock).
    readonly property var lockCommand: ["loginctl", "lock-session"]
    // O niri pede confirmação antes de sair.
    readonly property var logoutCommand: ["niri", "msg", "action", "quit"]

    // ── Notificações ─────────────────────────────────────────
    readonly property int notificationTimeout: 6000   // ms
}
