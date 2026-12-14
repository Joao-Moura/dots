import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

// Papel de parede (camada Background). Sem imagem: degradê azul.
PanelWindow {
    required property var modelData
    screen: modelData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "win7-wallpaper"
    color: "#0e3a6b"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#3d8fd1" }
            GradientStop { position: 0.6; color: "#1a5c9c" }
            GradientStop { position: 1.0; color: "#0b2f5a" }
        }
    }

    Image {
        anchors.fill: parent
        visible: Config.wallpaper !== ""
        source: Config.wallpaper !== "" ? "file://" + Config.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(width, height)
    }
}
