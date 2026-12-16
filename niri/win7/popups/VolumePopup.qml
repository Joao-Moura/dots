import QtQuick
import qs.common
import qs.services

// Mixer de volume no formato clássico do Windows 7: duas molduras de grupo
// (Dispositivo | Aplicativos) lado a lado, cada uma com colunas de slider.
PopupOverlay {
    id: root

    // Dispositivo padrão + uma coluna por app tocando.
    readonly property var columns: {
        const arr = [];
        arr.push({
            node: Audio.sink,
            name: Audio.nodeLabel(Audio.sink) || "Dispositivo",
            device: true
        });
        const s = Audio.streams;
        for (let i = 0; i < s.length; i++)
            arr.push({
                node: s[i],
                name: Audio.nodeLabel(s[i]),
                device: false
            });
        return arr;
    }
    readonly property var appCols: root.columns.slice(1)
    property bool deviceMenuOpen: false    // dropdown de troca de saída

    // Dimensões de projeto (antes da escala).
    readonly property int colW: 86
    readonly property int colHeight: 202
    readonly property int appSpacing: 10
    readonly property int boxPad: 12       // respiro interno da moldura
    readonly property int labelH: 16
    readonly property int labelGap: 6      // espaço entre o rótulo e as colunas
    readonly property int boxGap: 8        // espaço entre as duas molduras
    readonly property color boxLine: Theme.groupBoxLine   // cor da borda (um pouco mais escura)
    readonly property int boxH: root.labelH + root.labelGap + root.colHeight + root.boxPad

    readonly property int deviceBoxW: root.colW + 2 * root.boxPad
    readonly property int appsContentW: root.appCols.length * root.colW
                                        + Math.max(0, root.appCols.length - 1) * root.appSpacing
    readonly property int appsBoxW: root.appsContentW + 2 * root.boxPad
    // Molduras separadas por um espaço (boxGap).
    readonly property int contentW: root.deviceBoxW
                                    + (root.appCols.length > 0 ? root.boxGap + root.appsBoxW : 0)
    readonly property int appsBoxX: 8 + root.deviceBoxW + root.boxGap
    readonly property int colsY: 8 + root.labelH + root.labelGap

    popupWidth: Math.round((root.contentW + 16) * Config.scale)
    popupHeight: Math.round((root.boxH + 16) * Config.scale)

    function openAt(item) {
        openUnder(item);
    }

    // Ao fechar o mixer (clique fora / Esc), fecha também o dropdown.
    onVisibleChanged: if (!visible) root.deviceMenuOpen = false

    LightPanel {
        id: panel
        x: root.panelX
        y: root.panelY
        width: root.contentW + 16
        height: root.boxH + 16
        scale: Config.scale
        transformOrigin: Item.TopLeft

        // ── Molduras de grupo (desenhadas atrás das colunas) ──
        GroupBox {
            x: 8
            y: 8
            width: root.deviceBoxW
            height: root.boxH
            bgColor: panel.color
            lineColor: root.boxLine
            labelPad: 10
            text: "Dispositivo"
        }
        GroupBox {
            x: root.appsBoxX
            y: 8
            width: root.appsBoxW
            height: root.boxH
            bgColor: panel.color
            lineColor: root.boxLine
            labelPad: 10
            text: "Aplicativos"
            visible: root.appCols.length > 0
        }

        // ── Coluna do dispositivo ──
        VolumeColumn {
            id: deviceCol
            x: 8 + root.boxPad
            y: root.colsY
            width: root.colW
            height: root.colHeight
            node: root.columns[0].node
            name: root.columns[0].name
            device: true
            onDropdownClicked: root.deviceMenuOpen = !root.deviceMenuOpen
        }

        // ── Colunas dos aplicativos (com linha separadora entre elas) ──
        Row {
            x: root.appsBoxX + root.boxPad
            y: root.colsY
            spacing: 0

            Repeater {
                model: root.appCols

                delegate: Item {
                    id: appCell
                    required property var modelData
                    required property int index
                    width: root.colW + (index > 0 ? root.appSpacing : 0)
                    height: root.colHeight

                    // Linha separadora entre os apps (mesma cor da borda).
                    Separator {
                        vertical: true
                        visible: appCell.index > 0
                        x: Math.round(root.appSpacing / 2)
                        height: parent.height
                        color: root.boxLine
                    }

                    VolumeColumn {
                        x: appCell.index > 0 ? root.appSpacing : 0
                        width: root.colW
                        height: root.colHeight
                        node: appCell.modelData.node
                        name: appCell.modelData.name
                        device: false
                    }
                }
            }
        }

        // ── Dropdown de saída (lista de dispositivos, por cima de tudo) ──
        Rectangle {
            id: sinkMenu
            visible: root.deviceMenuOpen && Audio.sinks.length > 0
            x: 8
            y: deviceCol.y + 56         // logo abaixo do nome do dispositivo
            width: Math.min(176, panel.width - 16)
            height: sinkCol.implicitHeight + 6
            radius: 3
            color: "white"
            border.width: 1
            border.color: root.boxLine

            Column {
                id: sinkCol
                x: 3
                y: 3
                width: parent.width - 6

                Repeater {
                    model: Audio.sinks

                    MenuRow {
                        width: sinkCol.width
                        text: Audio.nodeLabel(modelData)
                        bold: modelData === Audio.sink
                        onTriggered: {
                            Audio.setDefaultSink(modelData);
                            root.deviceMenuOpen = false;
                        }
                    }
                }
            }
        }
    }
}
