import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

// Apps fixados + janelas abertas, agrupados por app_id (como no Win7).
// Usa o protocolo wlr-foreign-toplevel, que o niri implementa.
Item {
    id: root
    // Monitor desta barra: as janelas abertas listadas aqui são só
    // as que estão neste output (os fixados aparecem em todos).
    required property var screen
    readonly property string screenName: screen ? screen.name : ""
    signal groupMenuRequested(var group, var button, bool contextMenu)
    clip: true

    // Decide se uma janela pertence a este monitor. O Quickshell expõe
    // Toplevel.screens (via wlr output_enter/leave). Se a lista estiver
    // vazia (output ainda não reportado), atribui ao monitor focado,
    // para a janela aparecer exatamente uma vez — nunca sumir.
    function onThisScreen(t) {
        const scr = t.screens;
        if (scr && scr.length > 0) {
            for (let i = 0; i < scr.length; i++)
                if (scr[i] && scr[i].name === root.screenName)
                    return true;
            return false;
        }
        return Niri.focusedOutput === root.screenName;
    }

    readonly property var groups: {
        const _deps = Apps.all.length; // reavalia quando os .desktop carregam
        const result = [];
        const index = {};

        for (const id of Config.taskbarPinned) {
            if (!Apps.entryFor(id))
                continue;
            const g = { appId: id, pinned: true, toplevels: [] };
            index[id.toLowerCase()] = g;
            result.push(g);
        }

        const tls = ToplevelManager.toplevels.values;
        for (let i = 0; i < tls.length; i++) {
            const t = tls[i];
            if (!root.onThisScreen(t))
                continue;
            const key = (t.appId || "?").toLowerCase();
            let g = index[key];
            if (!g) {
                g = { appId: t.appId || "", pinned: false, toplevels: [] };
                index[key] = g;
                result.push(g);
            }
            g.toplevels.push(t);
        }
        return result;
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        x: 4
        spacing: 3

        Repeater {
            model: root.groups
            delegate: TaskButton {
                id: btn
                required property var modelData
                group: modelData
                height: root.height - 2
                onMenuRequested: contextMenu => root.groupMenuRequested(btn.group, btn, contextMenu)
            }
        }
    }
}
