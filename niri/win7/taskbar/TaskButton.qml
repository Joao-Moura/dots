import QtQuick
import Quickshell.Widgets
import qs.common

// Botão de app na barra.
//  Esquerdo: abre (sem janelas) / foca (1 janela) / lista (várias)
//  Meio: nova instância   Direito: jump list
GlassButton {
    id: root
    required property var group          // { appId, pinned, toplevels }
    signal menuRequested(bool contextMenu)

    readonly property var entry: {
        const _deps = Apps.all.length;
        return Apps.entryFor(group.appId);
    }
    readonly property int count: group.toplevels.length

    running: count > 0
    active: group.toplevels.some(t => t.activated)
    width: 58

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton) {
            Apps.launch(root.entry);
        } else if (mouse.button === Qt.RightButton) {
            root.menuRequested(true);
        } else if (root.count === 0) {
            Apps.launch(root.entry);
        } else if (root.count === 1) {
            root.group.toplevels[0].activate();
        } else {
            root.menuRequested(false);
        }
    }

    // Efeito de "pilha" quando há várias janelas do mesmo app
    Repeater {
        model: root.count > 1 ? 2 : 0
        Rectangle {
            required property int index
            x: root.width - 3 - index * 2
            y: 4 + index * 2
            width: 2
            height: root.height - 8 - index * 4
            radius: 1
            color: Qt.rgba(1, 1, 1, 0.35 - index * 0.12)
        }
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: 28
        source: root.entry ? Apps.iconForEntry(root.entry) : Apps.iconFor(root.group.appId)
    }
}
