import QtQuick
import Quickshell.Widgets
import qs.common
import qs.services

// Uma coluna do mixer clássico do Win7: cabeçalho, ícone, nome,
// slider vertical com marcações e, embaixo, checkbox de mudo.
Item {
    id: col
    property var node
    property string name: ""
    property bool device: false
    signal dropdownClicked()      // seta ▼ do dispositivo (trocar saída)

    readonly property var au: node ? node.audio : null
    readonly property bool hasAudio: !!au
    readonly property real vol: au ? au.volume : 0
    readonly property bool muted: au ? au.muted : false

    readonly property string iconSource: col.device
        ? Audio.speakerIcon
        : (Apps.iconForStream(col.node ? col.node.properties : null)
           || Apps.iconPath("multimedia-volume-control", "audio-volume-high"))

    implicitWidth: 86
    opacity: hasAudio ? 1 : 0.4

    // Ícone (o cabeçalho de grupo fica no VolumePopup, não por coluna)
    IconImage {
        id: icon
        anchors.top: parent.top
        anchors.topMargin: 2
        anchors.horizontalCenter: parent.horizontalCenter
        implicitSize: 32
        source: col.iconSource
    }

    // Nome do app / dispositivo (+ seta ▼ de troca de saída, se device)
    Item {
        id: nameRow
        anchors.top: icon.bottom
        anchors.topMargin: 3
        width: parent.width
        height: nameText.implicitHeight

        WText {
            id: nameText
            anchors.left: parent.left
            width: col.device ? parent.width - 16 : parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: col.name
        }
        WText {
            visible: col.device
            anchors.left: nameText.right
            anchors.leftMargin: 1
            anchors.verticalCenter: nameText.verticalCenter
            text: "▼"
            font.pixelSize: Config.fontGlyph
            color: dropArea.containsMouse ? Theme.link : Theme.textDim

            MouseArea {
                id: dropArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: col.dropdownClicked()
            }
        }
    }

    // Slider vertical com marcações
    AeroSlider {
        id: slider
        anchors.top: nameRow.bottom
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        width: 44
        height: 120
        vertical: true
        ticks: true
        enabled: col.hasAudio
        value: col.vol
        fillColor: col.muted ? Theme.sliderFillMuted : Theme.sliderFill
        wheelStep: 0.05
        onMoved: v => Audio.setNodeVolume(col.node, v)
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
                color: Theme.headerText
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
