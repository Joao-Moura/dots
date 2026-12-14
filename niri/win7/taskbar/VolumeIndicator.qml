import QtQuick
import qs.common
import qs.services

// Clique: controle de volume · Meio: mudo · Roda: ajusta
GlassButton {
    id: root
    signal popupRequested()

    implicitWidth: 28

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton)
            Audio.toggleMute();
        else
            root.popupRequested();
    }
    onWheel: wheel => Audio.setVolume(Audio.volume + wheel.angleDelta.y / 120 * 0.05)

    Image {
        anchors.centerIn: parent
        width: 18
        height: 18
        source: Audio.iconSource
        sourceClipRect: Audio.volumeIconClip   // tira a margem transparente
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}
