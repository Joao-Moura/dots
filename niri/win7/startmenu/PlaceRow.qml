import QtQuick
import qs.common

// Link do painel direito (vidro) do menu Iniciar.
MouseArea {
    id: root
    property string text: ""
    property bool bold: false

    implicitHeight: 30
    hoverEnabled: true

    Rectangle {
        anchors.fill: parent
        radius: 3
        visible: root.containsMouse
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.55)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.32) }
            GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.12) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.22) }
        }
    }

    GlassText {
        x: 10
        width: root.width - 20
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        font.bold: root.bold
        elide: Text.ElideRight
    }
}
