import QtQuick

// Separador fino reutilizável (linha de 1px na cor Theme.separator).
//
//   Separator { width: parent.width }                     // horizontal simples
//   Separator { vertical: true; height: parent.height }   // vertical
//   Separator { width: parent.width; padding: 3 }         // com respiro (em Column/Row)
//   Separator { width: parent.width; inset: 8 }           // linha encurtada nas pontas
//   Separator { ...; color: Qt.rgba(1,1,1,0.25) }         // cor custom (ex.: sobre vidro)
Item {
    id: root

    property bool vertical: false
    property int padding: 0          // espaço nas pontas, ao longo do eixo (p/ listas)
    property int inset: 0            // encurta a linha nas duas extremidades
    property color color: Theme.separator

    implicitWidth: vertical ? 1 + padding * 2 : 0
    implicitHeight: vertical ? 0 : 1 + padding * 2

    Rectangle {
        anchors.centerIn: parent
        width: root.vertical ? 1 : Math.max(0, root.width - root.inset * 2)
        height: root.vertical ? Math.max(0, root.height - root.inset * 2) : 1
        color: root.color
    }
}
