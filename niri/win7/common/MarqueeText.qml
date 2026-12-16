import QtQuick

// Texto que rola (vai-e-volta) quando não cabe na largura, para mostrar o
// nome completo. Se couber, fica parado e alinhado à esquerda.
//
// Uso:
//   MarqueeText {
//       width: parent.width
//       text: "..."; pixelSize: Config.fontLarge; bold: true; color: ...
//   }
Item {
    id: root

    property string text: ""
    property alias pixelSize: label.font.pixelSize
    property alias bold: label.font.bold
    property alias color: label.color

    property int pauseMs: 1500        // pausa nas pontas
    property real speedPxPerS: 35     // velocidade do rolamento

    // Liga/desliga a animação. Deixe false quando o popup estiver fechado
    // para não gastar CPU rolando algo que não está na tela.
    property bool active: true

    clip: true
    implicitHeight: label.implicitHeight

    // Quanto o texto excede a largura disponível (0 = cabe).
    readonly property real overflow: Math.max(0, label.implicitWidth - width)

    function relayout() {
        anim.stop();
        label.x = 0;                  // reseta pro começo
        if (active && overflow > 1)
            anim.start();
    }

    // Recalcula quando texto/largura mudam, ou ao (des)ativar (abrir/fechar).
    onTextChanged: Qt.callLater(relayout)
    onWidthChanged: Qt.callLater(relayout)
    onActiveChanged: relayout()
    Component.onCompleted: relayout()

    WText {
        id: label
        x: 0
        text: root.text
    }

    SequentialAnimation {
        id: anim
        loops: Animation.Infinite

        PauseAnimation { duration: root.pauseMs }
        NumberAnimation {
            target: label; property: "x"
            to: -root.overflow
            duration: Math.max(200, root.overflow / root.speedPxPerS * 1000)
            easing.type: Easing.InOutSine
        }
        PauseAnimation { duration: root.pauseMs }
        NumberAnimation {
            target: label; property: "x"
            to: 0
            duration: Math.max(200, root.overflow / root.speedPxPerS * 1000)
            easing.type: Easing.InOutSine
        }
    }
}
