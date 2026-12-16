import QtQuick

// Superfície clara padrão dos popups (música, mixer, calendário, jump list,
// submenu de energia). É a mesma "parte branca" do menu Iniciar
// (Theme.menuBg + Theme.menuBorder), para manter o visual padronizado.
// Quem precisar de outro fundo é só sobrescrever `color`/`gradient`.
Rectangle {
    id: root

    color: Theme.menuBg
    radius: 4
    border.width: 1
    border.color: Theme.menuBorder

    // Absorve cliques para não fechar o popup ao clicar no fundo do painel.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }
}
