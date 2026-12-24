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

    // Volume do dispositivo (saída padrão), teto dos apps. 1 até ficar pronto.
    readonly property real deviceVol: Audio.ready ? Audio.volume : 1
    // Volume "efetivo" exibido: para apps é RELATIVO ao dispositivo
    // (app × dispositivo), então um app a 100% com o dispositivo a 50% aparece
    // no máximo em 50%. A coluna do dispositivo mostra o próprio volume.
    readonly property real displayVol: col.device ? col.vol : col.vol * col.deviceVol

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
        // Mutado → mostra zero visualmente (arrastar desmuta e aplica o volume).
        value: col.muted ? 0 : col.displayVol
        fillColor: col.muted ? Theme.sliderFillMuted : Theme.sliderFill
        wheelStep: 0.05
        // App: a posição é o volume EFETIVO (relativo ao dispositivo), então
        // convertemos de volta para o volume próprio do app (app = efetivo /
        // dispositivo), limitado a 100% → o handle não passa do nível do
        // dispositivo. Dispositivo: aplica direto.
        onMoved: v => {
            if (col.device) {
                Audio.setNodeVolume(col.node, v);
            } else {
                const dv = col.deviceVol;
                Audio.setNodeVolume(col.node, dv > 0 ? Math.min(1, v / dv) : 0);
            }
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
            source: Audio.volumeIcon(col.displayVol, col.muted)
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
