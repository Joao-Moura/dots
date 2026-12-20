import QtQuick
import qs.common
import qs.services

// Botão central (play / pausar / continuar): círculo com gradiente sobre
// um anel #404143.
Item {
    id: cbtn

    // Bounds = tamanho do anel visível (sem margem transparente morta), para
    // os botões laterais poderem "colar" nele.
    width: 50
    height: 50
    opacity: MediaPlayer.canToggle ? 1 : 0.4

    // Anel/fundo (#404143) em volta do círculo com gradiente.
    Rectangle {
        id: cbBackdrop
        anchors.centerIn: parent
        width: 50
        height: 50
        radius: width / 2
        antialiasing: true
        color: Theme.mediaTrayBg
    }

    Rectangle {
        id: cbBg
        anchors.centerIn: parent
        width: 43
        height: 43
        radius: width / 2
        antialiasing: true
        gradient: Gradient {
            GradientStop { position: 0.00; color: "#839bc1" }
            GradientStop { position: 0.50; color: "#0e387a" }
            GradientStop { position: 1.00; color: "#30ace3" }
        }

        // Realce de hover / escurece ao pressionar.
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            antialiasing: true
            color: cbArea.pressed ? Qt.rgba(0, 0, 0, 0.18)
                : (cbArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent")
        }
    }

    Glyph {
        anchors.fill: cbBg
        kind: MediaPlayer.isPlaying ? "pause" : "play"
        fill: "#e9eef7"
        sizeFactor: 0.22
        barFactor: 0.085
    }

    MouseArea {
        id: cbArea
        anchors.fill: parent
        enabled: MediaPlayer.canToggle
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: MediaPlayer.playPause()
    }
}
