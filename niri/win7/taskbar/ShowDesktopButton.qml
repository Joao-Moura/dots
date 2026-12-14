import QtQuick
import qs.services

// Retângulo no canto direito: "Mostrar área de trabalho".
MouseArea {
    id: root
    implicitWidth: 15
    hoverEnabled: true
    onClicked: Niri.toggleDesktop()

    Rectangle {
        width: 1
        height: parent.height
        color: Qt.rgba(0, 0, 0, 0.5)
    }
    Rectangle {
        x: 1
        width: 1
        height: parent.height
        color: Qt.rgba(1, 1, 1, 0.25)
    }
    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 2
        color: root.pressed ? Qt.rgba(1, 1, 1, 0.15) : (root.containsMouse ? Qt.rgba(1, 1, 1, 0.28) : "transparent")
        border.width: root.containsMouse ? 1 : 0
        border.color: Qt.rgba(1, 1, 1, 0.5)
    }
}
