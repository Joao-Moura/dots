import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.popups

// Menu Iniciar: fixados / Todos os Programas / busca à esquerda,
// pastas e energia à direita. Teclado: digitar busca, ↑↓ navegam,
// Enter abre, Esc limpa/fecha.
PopupOverlay {
    id: root

    wantsKeyboard: true
    popupX: 0
    edgeMargin: 0
    popupMargin: 0
    popupWidth: Math.round(440 * Config.scale)
    popupHeight: Math.round(560 * Config.scale)

    property bool allPrograms: false
    property string query: ""
    property int selected: 0
    property bool powerMenuOpen: false

    readonly property var pinnedEntries: {
        const _deps = Apps.all.length;
        const out = [];
        for (const id of Config.startMenuPinned) {
            const e = Apps.entryFor(id);
            if (e)
                out.push(e);
        }
        return out;
    }

    readonly property string mode: query.trim() !== "" ? "search" : (allPrograms ? "all" : "pinned")
    readonly property var currentList: mode === "search" ? Apps.search(query)
                                     : (mode === "all" ? Apps.all : pinnedEntries)

    function toggleOn(s) {
        if (visible) {
            visible = false;
            return;
        }
        if (s)
            screen = s;
        searchInput.text = "";
        allPrograms = false;
        powerMenuOpen = false;
        selected = 0;
        visible = true;
    }

    onVisibleChanged: {
        if (visible)
            Qt.callLater(() => searchInput.forceActiveFocus());
    }
    onSelectedChanged: appList.positionViewAtIndex(selected, ListView.Contain)
    onModeChanged: selected = 0

    function launch(entry) {
        if (!entry)
            return;
        visible = false;
        Apps.launch(entry);
    }

    function run(cmd) {
        visible = false;
        Quickshell.execDetached(cmd);
    }

    // O nome da pasta vai como argumento posicional ($1), nunca
    // concatenado no script, então não há injeção de shell.
    function openPlace(xdg) {
        run(["sh", "-c", "exec xdg-open \"$(xdg-user-dir \"$1\")\"", "sh", xdg]);
    }

    // ── Moldura de vidro ─────────────────────────────────────
    Glass {
        id: frame
        x: root.panelX
        y: root.panelY
        // Desenhado em tamanho base e ampliado via escala (origem no
        // canto superior esquerdo, que fica em panelX/panelY).
        width: 440
        height: 560
        scale: Config.scale
        transformOrigin: Item.TopLeft
        glossy: false
        radius: 7

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: root.powerMenuOpen = false
        }

        // ── Painel branco (esquerda) ─────────────────────────
        Rectangle {
            id: leftPane
            x: 8
            y: 8
            width: 262
            height: parent.height - 8 - 46
            radius: 4
            color: Theme.menuBg
            border.width: 1
            border.color: Theme.menuBorder
            clip: true

            ListView {
                id: appList
                anchors.fill: parent
                anchors.margins: 4
                anchors.bottomMargin: root.mode === "search" ? 4 : 42
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                spacing: root.mode === "pinned" ? 2 : 0
                model: root.currentList

                header: WText {
                    width: appList.width
                    height: root.mode === "search" ? 26 : 0
                    visible: root.mode === "search"
                    leftPadding: 6
                    verticalAlignment: Text.AlignVCenter
                    text: "Programas (" + root.currentList.length + ")"
                    color: Theme.headerText
                    font.bold: true
                }

                delegate: AppRow {
                    required property var modelData
                    required property int index
                    width: appList.width
                    entry: modelData
                    iconSize: root.mode === "pinned" ? 32 : (root.mode === "search" ? 24 : 16)
                    highlighted: index === root.selected
                    subtitle: root.mode === "search" ? (modelData.genericName || "") : ""
                    onEntered: root.selected = index
                    onActivated: root.launch(modelData)
                }
            }

            // Indicador de rolagem
            Rectangle {
                visible: appList.contentHeight > appList.height
                x: appList.x + appList.width - width
                y: appList.y + appList.visibleArea.yPosition * appList.height
                width: 4
                height: appList.visibleArea.heightRatio * appList.height
                radius: 2
                color: Qt.rgba(0, 0, 0, 0.25)
            }

            WText {
                visible: root.mode === "search" && root.currentList.length === 0
                anchors.centerIn: parent
                text: "Nenhum item corresponde à pesquisa."
                color: Theme.textDim
            }

            // Rodapé: Todos os Programas / Voltar
            Separator {
                visible: root.mode !== "search"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: allBtn.top
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.bottomMargin: 3
            }

            MouseArea {
                id: allBtn
                visible: root.mode !== "search"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 4
                height: 32
                hoverEnabled: true
                onClicked: {
                    root.allPrograms = !root.allPrograms;
                    root.selected = 0;
                }

                SelectionHighlight {
                    anchors.fill: parent
                    active: allBtn.containsMouse
                }
                Row {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    WText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.allPrograms ? "◀" : "▶"
                        font.pixelSize: Config.fontGlyph
                        color: "#2c628b"
                    }
                    WText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.allPrograms ? "Voltar" : "Todos os Programas"
                    }
                }
            }
        }

        // ── Caixa de pesquisa ────────────────────────────────
        Rectangle {
            id: searchBox
            x: 14
            width: leftPane.width - 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            height: 26
            radius: 3
            color: "white"
            border.width: 1
            border.color: searchInput.activeFocus ? Theme.focusBorder : Theme.lightBorder

            TextInput {
                id: searchInput
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.right: searchIcon.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.font
                font.pixelSize: Config.fontBody
                color: Theme.text
                selectionColor: "#3399ff"
                clip: true
                selectByMouse: true
                maximumLength: 200

                onTextChanged: {
                    root.query = text;
                    root.selected = 0;
                }
                Keys.onEscapePressed: {
                    if (text !== "")
                        text = "";
                    else
                        root.visible = false;
                }
                Keys.onDownPressed: root.selected = Math.min(root.selected + 1, root.currentList.length - 1)
                Keys.onUpPressed: root.selected = Math.max(root.selected - 1, 0)
                Keys.onReturnPressed: root.launch(root.currentList[root.selected])
                Keys.onEnterPressed: root.launch(root.currentList[root.selected])
            }

            WText {
                visible: searchInput.text === ""
                anchors.left: searchInput.left
                anchors.verticalCenter: parent.verticalCenter
                text: "Pesquisar programas e arquivos"
                font.italic: true
                color: Theme.textDim
            }

            Glyph {
                id: searchIcon
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
                kind: "search"
                sizeFactor: 0.30           // lupa maior dentro do box
                fill: Theme.link           // lupa azul
            }
        }

        // ── Painel direito (vidro) ───────────────────────────
        Item {
            id: rightPane
            anchors.left: leftPane.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10

            // Foto do usuário (~/.face), saindo um pouco por cima da moldura
            Rectangle {
                id: avatarFrame
                anchors.horizontalCenter: parent.horizontalCenter
                y: -28
                width: 66
                height: 66
                radius: 7
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.55)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.85) }
                    GradientStop { position: 0.5; color: Qt.rgba(0.80, 0.88, 0.96, 0.85) }
                    GradientStop { position: 1.0; color: Qt.rgba(0.62, 0.74, 0.88, 0.85) }
                }

                Image {
                    id: face
                    anchors.fill: parent
                    anchors.margins: 6
                    source: Config.logoSource
                    sourceSize: Qt.size(108, 108)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                IconImage {
                    visible: !face.visible
                    anchors.centerIn: parent
                    implicitSize: 44
                    source: Apps.iconPath("avatar-default", "user-identity")
                }
            }

            Column {
                id: links
                anchors.top: avatarFrame.bottom
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 1

                PlaceRow {
                    width: links.width
                    text: Config.userName
                    bold: true
                    onClicked: root.run(["xdg-open", Config.home])
                }

                Repeater {
                    model: Config.places
                    delegate: PlaceRow {
                        required property var modelData
                        width: links.width
                        text: modelData.label
                        onClicked: root.openPlace(modelData.xdg)
                    }
                }

                Separator {
                    width: links.width
                    padding: 5
                    inset: 8
                    color: Qt.rgba(1, 1, 1, 0.25)   // sobre o vidro escuro
                }

                PlaceRow {
                    width: links.width
                    text: "Computador"
                    onClicked: root.run(Config.computerCommand)
                }
                PlaceRow {
                    width: links.width
                    text: "Painel de Controle"
                    onClicked: root.run(Config.controlPanelCommand)
                }
            }

            // Desligar + seta
            Row {
                id: powerRow
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.bottom: parent.bottom
                spacing: 0

                GlassButton {
                    running: true
                    width: 86
                    height: 26
                    onClicked: root.run(Config.shutdownCommand)
                    GlassText {
                        anchors.centerIn: parent
                        text: "Desligar"
                    }
                }
                GlassButton {
                    running: true
                    active: root.powerMenuOpen
                    width: 24
                    height: 26
                    onClicked: root.powerMenuOpen = !root.powerMenuOpen
                    GlassText {
                        anchors.centerIn: parent
                        text: "▶"
                        font.pixelSize: Config.fontGlyph
                    }
                }
            }
        }

        // Submenu de energia (abre à direita, como no Win7)
        LightPanel {
            id: powerMenu
            visible: root.powerMenuOpen
            x: rightPane.x + powerRow.x + powerRow.width + 2
            y: rightPane.y + powerRow.y + powerRow.height - height
            width: 170
            height: powerCol.implicitHeight + 8

            // Faixa (gutter) azul-clara à esquerda, como no menu do Win7.
            Rectangle {
                id: gutter
                x: 1
                y: 1
                width: 24
                height: parent.height - 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#edf3fb" }
                    GradientStop { position: 1.0; color: "#dbe6f4" }
                }
                // divisória sutil à direita do gutter
                Separator {
                    vertical: true
                    anchors.right: parent.right
                    height: parent.height
                }
            }

            Column {
                id: powerCol
                x: 4
                y: 4
                width: parent.width - 8

                MenuRow {
                    width: powerCol.width
                    inset: 18                 // recua o texto p/ depois do gutter
                    hoverTintAlpha: 0.4    // realce não tampa o gutter
                    text: "Fazer logoff"
                    onTriggered: root.run(Config.logoutCommand)
                }
                MenuRow {
                    width: powerCol.width
                    inset: 18
                    hoverTintAlpha: 0.4
                    text: "Bloquear"
                    onTriggered: root.run(Config.lockCommand)
                }

                // Separador: sessão (logoff/bloquear) × energia, como no Win7
                Separator {
                    width: powerCol.width
                    padding: 3
                }

                MenuRow {
                    width: powerCol.width
                    inset: 18
                    hoverTintAlpha: 0.4
                    text: "Reiniciar"
                    onTriggered: root.run(Config.rebootCommand)
                }

                // Separador: reiniciar × suspender
                Separator {
                    width: powerCol.width
                    padding: 3
                }

                MenuRow {
                    width: powerCol.width
                    inset: 18
                    hoverTintAlpha: 0.4
                    text: "Suspender"
                    onTriggered: root.run(Config.suspendCommand)
                }
            }
        }
    }
}
