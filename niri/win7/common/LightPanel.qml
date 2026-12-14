import QtQuick

// Painel claro (calendário, volume, listas de janelas).
Rectangle {
    radius: 4
    border.width: 1
    border.color: Theme.lightBorder
    gradient: Gradient {
        GradientStop { position: 0.0; color: Theme.lightTop }
        GradientStop { position: 1.0; color: Theme.lightBottom }
    }

    // Absorve cliques para não fechar o popup ao clicar no fundo do painel.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }
}
