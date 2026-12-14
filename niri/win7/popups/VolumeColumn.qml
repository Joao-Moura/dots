import QtQuick
import Quickshell.Widgets
import qs.common
import qs.services

// Uma coluna do mixer clássico do Win7: cabeçalho, ícone, nome,
// slider vertical com marcações e, embaixo, checkbox de mudo.
Item {
    id: col
    property var node
    property string header: ""
    property string name: ""
    property bool device: false

    readonly property var au: node ? node.audio : null
    readonly property bool hasAudio: !!au
    readonly property real vol: au ? au.volume : 0
    readonly property bool muted: au ? au.muted : false

    readonly property string iconSource: col.device
        ? Apps.iconPath("audio-speakers", "audio-volume-high")
        : (Apps.iconForStream(col.node ? col.node.properties : null)
           || Apps.iconPath("multimedia-volume-control", "audio-volume-high"))

    implicitWidth: 86
    opacity: hasAudio ? 1 : 0.4

    // Cabeçalho
    WText {
        id: head
        anchors.top: parent.top
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: col.header
        color: Theme.textDim
    }

    // Ícone
    IconImage {
        id: icon
        anchors.top: head.bottom
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        implicitSize: 32
        source: col.iconSource
    }

    // Nome do app / dispositivo
    WText {
        id: nameText
        anchors.top: icon.bottom
        anchors.topMargin: 3
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: col.name
    }

    // Slider vertical com marcações
    Item {
        id: slider
        anchors.top: nameText.bottom
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        width: 44
        height: 120
        enabled: col.hasAudio

        // Marcações (11 traços de cada lado)
        Repeater {
            model: 11
            Rectangle {
                required property int index
                x: 3
                y: index * (slider.height - 1) / 10
                width: 6
                height: 1
                color: "#9aa7bb"
            }
        }
        Repeater {
            model: 11
            Rectangle {
                required property int index
                x: slider.width - 9
                y: index * (slider.height - 1) / 10
                width: 6
                height: 1
                color: "#9aa7bb"
            }
        }

        Rectangle {
            id: track
            anchors.horizontalCenter: parent.horizontalCenter
            width: 5
            height: parent.height
            radius: 2
            color: "#d5dce6"
            border.color: "#8796ad"
        }
        Rectangle {
            anchors.horizontalCenter: track.horizontalCenter
            anchors.bottom: track.bottom
            width: 5
            height: track.height * Math.max(0, Math.min(1, col.vol))
            radius: 2
            color: col.muted ? "#9aa5b5" : "#3c7fd1"
        }
        Rectangle {
            id: handle
            anchors.horizontalCenter: parent.horizontalCenter
            width: 22
            height: 11
            radius: 2
            y: (1 - Math.max(0, Math.min(1, col.vol))) * (slider.height - height)
            border.color: "#6f86a6"
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#ffffff" }
                GradientStop { position: 1.0; color: "#cfdcec" }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: col.hasAudio
            function setFrom(y) {
                Audio.setNodeVolume(col.node, 1 - Math.max(0, Math.min(1, y / height)));
            }
            onPressed: mouse => setFrom(mouse.y)
            onPositionChanged: mouse => { if (pressed) setFrom(mouse.y); }
            onWheel: wheel => Audio.setNodeVolume(col.node, col.vol + wheel.angleDelta.y / 120 * 0.05)
        }
    }

    // Mudo: checkbox + ícone de alto-falante
    Row {
        anchors.top: slider.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 5

        Rectangle {
            id: check
            width: 14
            height: 14
            radius: 2
            color: "white"
            border.width: 1
            border.color: "#7f91a8"
            anchors.verticalCenter: parent.verticalCenter

            WText {
                anchors.centerIn: parent
                visible: col.muted
                text: "✓"
                font.pixelSize: Config.fontSmall
                color: "#1e3287"
            }
            MouseArea {
                anchors.fill: parent
                enabled: col.hasAudio
                cursorShape: Qt.PointingHandCursor
                onClicked: Audio.toggleNodeMute(col.node)
            }
        }

        Image {
            width: 14
            height: 14
            anchors.verticalCenter: parent.verticalCenter
            source: Audio.volumeIcon(col.vol, col.muted)
            sourceClipRect: Audio.volumeIconClip
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
            MouseArea {
                anchors.fill: parent
                enabled: col.hasAudio
                cursorShape: Qt.PointingHandCursor
                onClicked: Audio.toggleNodeMute(col.node)
            }
        }
    }
}
