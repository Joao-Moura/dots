# win7 — shell estilo Windows 7 para Quickshell + niri

Barra de tarefas Aero, botão Iniciar, menu Iniciar com busca, bandeja,
volume, bateria, relógio com calendário, notificações em balão,
"Mostrar área de trabalho" e papel de parede.

## Estrutura

```
win7/
├── shell.qml               ponto de entrada (barra por monitor, menu, IPC)
├── common/                 Config, Theme, Apps + componentes (vidro, botões, popups)
├── services/               Niri (event-stream), Audio (PipeWire)
├── taskbar/                barra, orbe, botões de apps, bandeja, relógio…
├── startmenu/              menu Iniciar
├── popups/                 lista de janelas, volume, calendário
├── notifications/          servidor de notificações + balões
└── desktop/                papel de parede
```

## Instalação

1. Extraia para `~/.config/quickshell/win7` (precisa ficar `~/.config/quickshell/win7/shell.qml`).
2. Pare o DMS. Só um programa pode ser o servidor de notificações e o da
   bandeja por vez, então os dois shells não rodam juntos.
   Para testar na hora: `pkill -x qs; pkill -x quickshell; qs -c win7`
3. No `~/.config/niri/config.kdl`, troque a inicialização do DMS por esta:

```kdl
spawn-at-startup "qs" "-c" "win7"

binds {
    // Abrir/fechar o menu Iniciar
    Mod+D { spawn "qs" "-c" "win7" "ipc" "call" "startmenu" "toggle"; }
    // Mostrar área de trabalho
    Mod+Shift+D { spawn "qs" "-c" "win7" "ipc" "call" "desktop" "toggle"; }
}
```

Os atalhos que chamavam `dms ipc call …` param de funcionar. Remova ou troque esses atalhos.

Requisitos: Quickshell 0.2 ou mais novo (a versão que o DMS usa já serve).
Opcionais: `xdg-user-dirs`, `pavucontrol` (botão "Mixer"), `upower` (bateria),
um bloqueador de tela que responda ao `loginctl lock-session` (ex.: swayidle + swaylock),
e applets de bandeja como `nm-applet --indicator` e `blueman-applet`.

## Personalizar

Quase tudo fica em `common/Config.qml` (o "Painel de Controle" do menu abre esse arquivo):

- `taskbarPinned`: apps fixados na barra. Use o `app_id` que aparece em `niri msg windows`.
- `startMenuPinned`: apps fixados no menu Iniciar (IDs de `.desktop`).
- `fontFamily`: use `"Segoe UI"` se tiver essa fonte instalada.
- `wallpaper` / `enableWallpaper`: deixe `false` se já usa swaybg/swww.
- `startIcon`: ícone do orbe (padrão `start-here`, que em muitos temas é o logo da distro).
- Comandos de energia, mixer, bloqueio etc. são listas de argumentos.

Cores e transparência ficam em `common/Theme.qml`. Ao salvar, o Quickshell recarrega sozinho.

## Uso

- **Botão de app:** clique esquerdo abre o app (sem janelas), foca a janela (1 janela) ou mostra a lista de janelas (várias).
  Clique do meio abre uma nova instância. Clique direito abre a jump list (nova janela, fechar).
- **Menu Iniciar:** é só digitar para buscar. ↑/↓ navegam, Enter abre e Esc limpa a busca ou fecha o menu.
- **Volume:** clique abre o controle, a roda do mouse ajusta e o clique do meio deixa mudo.
- **Canto direito:** "Mostrar área de trabalho".

## Limitações (por causa do niri / Wayland)

- O niri não tem minimizar. "Mostrar área de trabalho" leva você ao workspace vazio
  do monitor e o segundo clique traz de volta.
- Não há miniaturas ao vivo das janelas. A lista mostra os títulos.
- A translucidez é desenhada pelo próprio shell. Desfoque (blur) de verdade depende do compositor.
- Rede e Bluetooth aparecem pelos ícones da bandeja (applets), não por um painel próprio.

## Segurança

- Nenhum comando passa por shell com texto interpolado. Tudo usa `execDetached([...])`
  ou `DesktopEntry.execute()`. O único `sh -c` (abrir pastas XDG) recebe o nome da pasta como argumento posicional `$1`.
- O conteúdo das notificações é exibido como texto puro, com a marcação removida. O servidor
  anuncia que não aceita HTML, links nem imagens no corpo.
- Imagens de notificações só são carregadas de caminhos locais. URLs remotas são ignoradas,
  o que evita rastreamento por pixel.
- Não há segredos nem credenciais na config.
