import QtQuick

// Botão translúcido da barra (realce ao passar o mouse).
// running = tem janelas abertas; active = janela focada.
MouseArea {
    id: root
    property bool active: false
    property bool running: false
    property real radius: 3

    readonly property bool lit: containsMouse || pressed || active

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: root.radius
        visible: root.running || root.lit
        opacity: root.pressed ? 0.75 : 1
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, root.lit ? 0.60 : 0.30)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.lit ? (root.active ? 0.42 : 0.32) : 0.16) }
            GradientStop { position: 0.49; color: Qt.rgba(1, 1, 1, root.lit ? 0.14 : 0.06) }
            GradientStop { position: 0.51; color: Qt.rgba(1, 1, 1, root.lit ? 0.04 : 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, root.lit ? (root.active ? 0.26 : 0.14) : 0.05) }
        }

        // Contorno escuro externo
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: parent.radius + 1
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.35)
        }
    }
}
