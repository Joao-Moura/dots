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
        focus: true
        acceptedButtons: Qt.AllButtons
        onPressed: overlay.visible = false
        Keys.onEscapePressed: overlay.visible = false
    }
}
