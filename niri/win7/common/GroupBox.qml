import QtQuick

// Moldura de grupo (fieldset) estilo Win7: borda retangular completa com o
// rótulo "quebrando" a borda de cima, à esquerda. É só a moldura — o conteúdo
// é posicionado por cima (dentro, com respiro) por quem usa.
Item {
    id: root

    property alias text: label.text
    property color lineColor: Theme.separator
    property color bgColor: Theme.menuBg       // = fundo do painel (máscara sob o rótulo)
    property int labelPad: 8

    // Borda completa; o topo passa na metade do rótulo.
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Math.round(label.height / 2)
        color: "transparent"
        radius: 2
        border.width: 1
        border.color: root.lineColor
    }

    // Máscara: apaga o trecho da borda de cima atrás do rótulo.
    Rectangle {
        x: label.x - 3
        y: 0
        width: label.width + 6
        height: Math.round(label.height / 2) + 1
        color: root.bgColor
    }

    WText {
        id: label
        x: root.labelPad
        y: 0
        color: Theme.text
    }
}
