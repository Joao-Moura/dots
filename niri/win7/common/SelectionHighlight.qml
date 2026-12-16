import QtQuick

// Realce de seleção/hover no estilo Aero (borda azul + gradiente claro).
// Use como overlay (anchors.fill) numa célula/linha com MouseArea:
//
//   SelectionHighlight { anchors.fill: parent; active: area.containsMouse }
//   SelectionHighlight { ...; tintAlpha: 0.28 }   // fundo mais translúcido
//   SelectionHighlight { ...; radius: 2 }          // cantos (padrão 3)
Rectangle {
    id: root

    property bool active: false
    property real tintAlpha: 1.0     // 1 = preenchido; <1 = deixa ver o fundo

    visible: active
    radius: 3
    color: "transparent"
    border.width: 1
    border.color: Theme.selBorder
    gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.alpha(Theme.selTop, root.tintAlpha) }
        GradientStop { position: 1.0; color: Qt.alpha(Theme.selBottom, root.tintAlpha) }
    }
}
