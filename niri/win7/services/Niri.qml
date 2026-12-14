pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Estado do niri via `niri msg --json event-stream`.
// Usado para saber o monitor focado e para "Mostrar área de trabalho".
Singleton {
    id: root

    property var workspaces: ({})      // id -> objeto workspace do niri
    property var desktopReturnIdx: null
    property string desktopOutput: ""

    readonly property string focusedOutput: {
        for (const id in workspaces)
            if (workspaces[id].is_focused)
                return workspaces[id].output || "";
        return "";
    }

    // Versão reativa de focusedScreen(): reavalia sozinha quando o
    // foco muda, para que elementos (ex.: notificações) sigam o
    // monitor ativo via binding.
    readonly property var focusedScreenObj: {
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++)
            if (screens[i].name === root.focusedOutput)
                return screens[i];
        return screens.length > 0 ? screens[0] : null;
    }

    function focusedScreen() {
        return root.focusedScreenObj;
    }

    function action(args) {
        Quickshell.execDetached(["niri", "msg", "action"].concat(args));
    }

    // O niri não tem "minimizar". Em vez disso, vamos para o último
    // workspace vazio do monitor atual e, no segundo clique, voltamos.
    function toggleDesktop() {
        const list = Object.values(workspaces);
        const focused = list.find(w => w.is_focused);
        if (!focused)
            return;

        if (desktopReturnIdx !== null && desktopOutput === focused.output && focused.active_window_id === null) {
            action(["focus-workspace", String(desktopReturnIdx)]);
            desktopReturnIdx = null;
            return;
        }

        const empty = list.filter(w => w.output === focused.output && w.active_window_id === null)
                          .sort((a, b) => a.idx - b.idx)
                          .pop();
        if (!empty || empty.id === focused.id)
            return;
        desktopReturnIdx = focused.idx;
        desktopOutput = focused.output;
        action(["focus-workspace", String(empty.idx)]);
    }

    function handleEvent(line) {
        let ev;
        try {
            ev = JSON.parse(line);
        } catch (e) {
            return; // linha inválida: ignora
        }

        if (ev.WorkspacesChanged) {
            const map = {};
            for (const w of ev.WorkspacesChanged.workspaces)
                map[w.id] = w;
            workspaces = map;
        } else if (ev.WorkspaceActivated) {
            const id = ev.WorkspaceActivated.id;
            const focused = ev.WorkspaceActivated.focused;
            const target = workspaces[id];
            if (!target)
                return;
            const map = {};
            for (const k in workspaces) {
                const w = Object.assign({}, workspaces[k]);
                if (w.output === target.output)
                    w.is_active = (w.id === id);
                if (focused)
                    w.is_focused = (w.id === id);
                map[k] = w;
            }
            workspaces = map;
        } else if (ev.WorkspaceActiveWindowChanged) {
            const wid = ev.WorkspaceActiveWindowChanged.workspace_id;
            if (!workspaces[wid])
                return;
            const map = Object.assign({}, workspaces);
            map[wid] = Object.assign({}, map[wid], {
                active_window_id: ev.WorkspaceActiveWindowChanged.active_window_id
            });
            workspaces = map;
        }
    }

    Process {
        id: stream
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: line => root.handleEvent(line)
        }
        onExited: restartTimer.start()
    }

    Timer {
        id: restartTimer
        interval: 3000
        onTriggered: stream.running = true
    }
}
