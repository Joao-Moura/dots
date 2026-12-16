import QtQuick
import Quickshell.Widgets
import qs.common

// Orbe do botão Iniciar com logo personalizado (Config.logoSource).
MouseArea {
    id: root
    property bool open: false
    readonly property bool lit: containsMouse || open

    implicitWidth: 52
    hoverEnabled: true

    // Brilho atrás do orbe ao passar o mouse
    Rectangle {
        anchors.centerIn: orb
        width: orb.width + 10
        height: width
        radius: width / 2
        color: Qt.rgba(0.45, 0.80, 1.0, root.lit ? 0.28 : 0)
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    Rectangle {
        id: orb
        anchors.centerIn: parent
        width: Math.min(parent.height - 2, 36)
        height: width
        radius: width / 2
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.6)
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.lit ? "#8fd8ff" : "#5c9fd6" }
            GradientStop { position: 0.5; color: root.lit ? "#2a8be0" : "#1d5ca3" }
            GradientStop { position: 0.85; color: root.lit ? "#1677d0" : "#0d3a72" }
            GradientStop { position: 1.0; color: root.lit ? "#5fc4ff" : "#2c6fb5" }
        }

        // Logo preenchendo o orbe, recortado em círculo.
        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: width / 2
            color: "transparent"

            Image {
                anchors.fill: parent
                source: Config.logoSource
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
            }
        }

        // Reflexo de vidro na metade de cima
        Rectangle {
            x: parent.width * 0.16
            y: parent.height * 0.05
            width: parent.width * 0.68
            height: parent.height * 0.46
            radius: height / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.70) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.04) }
            }
        }

        // Anel claro
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.45)
        }
    }
}
