import QtQuick
import qs.common
import qs.services

// Mixer de volume no formato clássico do Windows 7: colunas lado a
// lado (Dispositivo + um por aplicativo), cada uma com slider vertical.
PopupOverlay {
    id: root

    // Dispositivo padrão + uma coluna por app tocando.
    readonly property var columns: {
        const arr = [];
        arr.push({
            node: Audio.sink,
            header: "Dispositivo",
            name: Audio.nodeLabel(Audio.sink) || "Dispositivo",
            device: true
        });
        const s = Audio.streams;
        for (let i = 0; i < s.length; i++)
            arr.push({
                node: s[i],
                header: "Aplicativo",
                name: Audio.nodeLabel(s[i]),
                device: false
            });
        return arr;
    }

    readonly property int colHeight: 224

    popupWidth: Math.round((rowLayout.implicitWidth + 16) * Config.scale)
    popupHeight: Math.round((root.colHeight + 16) * Config.scale)

    function openAt(item) {
        const p = item.mapToItem(null, 0, 0);
        popupX = p.x + item.width / 2 - popupWidth / 2;
        visible = true;
    }

    LightPanel {
        x: root.panelX
        y: root.panelY
        width: rowLayout.implicitWidth + 16
        height: root.colHeight + 16
        scale: Config.scale
        transformOrigin: Item.TopLeft

        Row {
            id: rowLayout
            x: 8
            y: 8
            height: root.colHeight
            spacing: 0

            Repeater {
                model: root.columns

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    width: 86 + (index > 0 ? 11 : 0)
                    height: rowLayout.height

                    // Separador vertical entre colunas
                    Rectangle {
                        visible: cell.index > 0
                        x: 5
                        width: 1
                        height: parent.height * 0.82
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.separator
                    }

                    VolumeColumn {
                        x: cell.index > 0 ? 11 : 0
                        width: 86
                        height: parent.height
                        node: cell.modelData.node
                        header: cell.modelData.header
                        name: cell.modelData.name
                        device: cell.modelData.device
                    }
                }
            }
        }
    }
}
