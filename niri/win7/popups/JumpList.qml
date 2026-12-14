import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

// Lista de janelas de um app / "jump list" do clique direito.
PopupOverlay {
    id: root

    property var group: null
    property bool contextMenu: false

    readonly property var entry: group ? Apps.entryFor(group.appId) : null
    readonly property var windows: group ? group.toplevels : []

    // Se uma janela abrir/fechar, a lista fica desatualizada: fecha.
    readonly property var toplevelSnapshot: ToplevelManager.toplevels.values
    onToplevelSnapshotChanged: visible = false

    popupWidth: Math.round(280 * Config.scale)
    popupHeight: (col.implicitHeight + 12) * Config.scale

    function openFor(g, button, ctx) {
        group = g;
        contextMenu = ctx;
        const p = button.mapToItem(null, 0, 0);
        popupX = p.x + button.width / 2 - popupWidth / 2;
        visible = true;
    }

    function closeAll() {
        for (const t of root.windows)
            t.close();
        visible = false;
    }

    LightPanel {
        x: root.panelX
        y: root.panelY
        width: 280
        height: col.implicitHeight + 12
        scale: Config.scale
        transformOrigin: Item.TopLeft

        Column {
            id: col
            x: 6
            y: 6
            width: parent.width - 12
            spacing: 1

            WText {
                visible: root.windows.length > 0
                text: "Janelas"
                color: Theme.headerText
                font.bold: true
                leftPadding: 6
                topPadding: 2
                bottomPadding: 4
            }

            Repeater {
                model: root.windows
                delegate: MenuRow {
                    required property var modelData
                    width: col.width
                    iconSource: Apps.iconFor(root.group ? root.group.appId : "")
                    text: modelData ? (modelData.title || (root.group ? root.group.appId : "")) : ""
                    bold: modelData ? modelData.activated : false
                    closable: true
                    onTriggered: {
                        modelData.activate();
                        root.visible = false;
                    }
                    onCloseRequested: modelData.close()
                }
            }

            Rectangle {
                visible: root.windows.length > 0 && root.contextMenu
                width: col.width
                height: 9
                color: "transparent"
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    height: 1
                    color: Theme.separator
                }
            }

            MenuRow {
                visible: root.contextMenu || root.windows.length === 0
                width: col.width
                text: root.entry ? root.entry.name : (root.group ? root.group.appId : "")
                iconSource: root.entry ? Apps.iconForEntry(root.entry) : ""
                onTriggered: {
                    Apps.launch(root.entry);
                    root.visible = false;
                }
            }

            MenuRow {
                visible: root.contextMenu && root.windows.length > 0
                width: col.width
                text: root.windows.length > 1 ? "Fechar todas as janelas" : "Fechar janela"
                iconSource: Apps.iconPath("window-close")
                onTriggered: root.closeAll()
            }
        }
    }
}
