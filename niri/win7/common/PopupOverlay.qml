import QtQuick
import Quickshell
import Quickshell.Wayland

// Janela transparente em tela cheia que hospeda um popup.
// Clicar fora do conteúdo (ou Esc) fecha.
// O conteúdo deve se posicionar em (panelX, panelY) com
// tamanho (popupWidth, popupHeight).
PanelWindow {
    id: overlay

    property real popupX: 0          // x desejado (coordenadas da tela)
    property real popupWidth: 200
    property real popupHeight: 200
    property int popupMargin: 6       // distância acima da barra
    property int edgeMargin: 4        // distância mínima das bordas
    property bool wantsKeyboard: false

    readonly property real panelX: Math.max(edgeMargin, Math.min(popupX, backdrop.width - popupWidth - edgeMargin))
    // Acima da barra; nunca deixa o topo sair da tela (telas baixas).
    readonly property real panelY: Math.max(edgeMargin, backdrop.height - Config.barHeightScaled - popupMargin - popupHeight)

    // Posicionamento relativo a um item da barra (coordenadas da tela).
    // Centraliza o popup sob o item (botão de mídia, volume, app…).
    function openUnder(item) {
        const p = item.mapToItem(null, 0, 0);
        popupX = p.x + item.width / 2 - popupWidth / 2;
        visible = true;
    }
    // Alinha a borda direita do popup à borda direita do item (ex.: relógio).
    function openRightAlignedTo(item) {
        const p = item.mapToItem(null, 0, 0);
        popupX = p.x + item.width - popupWidth;
        visible = true;
    }

    visible: false
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "win7-popup"
    WlrLayershell.keyboardFocus: !visible ? WlrKeyboardFocus.None
        : (wantsKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)

    MouseArea {
        id: backdrop
        anchors.fill: parent
        // Atrás do conteúdo: o painel (LightPanel) e seus controles ficam por
        // cima e recebem os cliques; o backdrop só pega cliques FORA do painel.
        z: -1
        focus: true
        acceptedButtons: Qt.AllButtons
        // Fecha só quando o clique cai FORA do painel. Cliques DENTRO são
        // repassados (accepted=false) para os controles do conteúdo — assim
        // os botões/seek do mini-player funcionam sem o popup se fechar.
        onPressed: mouse => {
            const inside = mouse.x >= overlay.panelX
                && mouse.x <= overlay.panelX + overlay.popupWidth
                && mouse.y >= overlay.panelY
                && mouse.y <= overlay.panelY + overlay.popupHeight;
            if (inside)
                mouse.accepted = false;
            else
                overlay.visible = false;
        }
        Keys.onEscapePressed: overlay.visible = false
    }
}
