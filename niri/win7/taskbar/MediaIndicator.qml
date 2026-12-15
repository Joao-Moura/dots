import QtQuick
import Quickshell
import qs.common
import qs.services

// Botão de mídia: logo do Windows Media Player na barra. Só aparece
// quando há um player MPRIS ativo.
// Clique: abre o controle · Meio: play/pausar · Roda: faixa anterior/próxima
GlassButton {
    id: root
    signal popupRequested()

    // Logo local (win7/icons/wmp-logo.png), referenciada pela pasta do config.
    readonly property string logoSource: {
        let d = Quickshell.shellDir;
        if (!d.startsWith("file://"))
            d = "file://" + d;
        return d + "/icons/wmp-logo.png";
    }

    // Ícone sempre visível na barra (clique abre o controle mesmo sem
    // nada tocando). A detecção de reprodução real fica para o popup.
    visible: true
    implicitWidth: 26

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton)
            MediaPlayer.playPause();
        else
            root.popupRequested();
    }
    onWheel: wheel => {
        if (wheel.angleDelta.y < 0)
            MediaPlayer.next();
        else
            MediaPlayer.previous();
    }

    Image {
        anchors.centerIn: parent
        width: 18
        height: 18
        source: root.logoSource
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}
