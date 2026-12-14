pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: !!(sink && sink.audio)
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false

    readonly property string iconName: {
        if (!ready || muted || volume <= 0.001)
            return "audio-volume-muted";
        if (volume < 0.34)
            return "audio-volume-low";
        if (volume < 0.67)
            return "audio-volume-medium";
        return "audio-volume-high";
    }

    // ── Ícones locais (win7/icons/*.png) ─────────────────────
    // PNGs soltos não são achados por nome no tema XDG, então são
    // referenciados por caminho a partir da pasta do config.
    readonly property string iconDir: {
        let d = Quickshell.shellDir;
        if (!d.startsWith("file://"))
            d = "file://" + d;
        return d + "/icons/";
    }

    // Os PNGs têm margem transparente assimétrica (desenho em 16x16
    // dentro de um quadro 20x20, começando em 3,2). Este recorte tira
    // a margem para o ícone não parecer menor/deslocado que os demais.
    readonly property rect volumeIconClip: Qt.rect(3, 2, 16, 16)

    // Caminho do ícone de volume conforme o estado (mudo/0/baixo/médio/alto).
    function volumeIcon(v, m) {
        if (m)
            return iconDir + "audio-volume-muted-blocking-panel.png";
        if (v < 0.34)
            return iconDir + "audio-volume-low-zero-panel.png";
        if (v < 0.67)
            return iconDir + "audio-volume-medium-panel.png";
        return iconDir + "audio-volume-high-panel.png";
    }

    // Conveniência para o sink padrão (ícone da barra de tarefas).
    readonly property string iconSource: volumeIcon(volume, ready ? muted : true)

    function setVolume(v) {
        if (!ready)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute() {
        if (ready)
            sink.audio.muted = !sink.audio.muted;
    }

    // ── Streams por aplicação (zen, spotify, …) ──────────────
    // Nós de reprodução de apps (flag AudioOutStream).
    readonly property var streams: {
        const out = [];
        const nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isStream && n.audio
                && (n.type & PwNodeType.AudioOutStream) === PwNodeType.AudioOutStream)
                out.push(n);
        }
        return out;
    }

    // Nome amigável do app para rotular a coluna do mixer.
    function nodeLabel(n) {
        if (!n)
            return "";
        const p = n.properties || ({});
        return p["application.name"] || p["media.name"] || n.description || n.nickname || n.name || "Aplicativo";
    }

    // Nome de ícone do tema, se o app informar (pode vir vazio).
    function nodeIcon(n) {
        const p = (n && n.properties) || ({});
        return p["application.icon-name"] || p["media.icon-name"] || "";
    }

    // Controle genérico por nó (serve para o sink padrão e para streams).
    function setNodeVolume(n, v) {
        if (!n || !n.audio)
            return;
        n.audio.muted = false;
        n.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleNodeMute(n) {
        if (n && n.audio)
            n.audio.muted = !n.audio.muted;
    }

    // Rastreia o sink padrão + todos os streams, para os volumes
    // atualizarem reativamente na UI.
    PwObjectTracker {
        objects: {
            const arr = root.streams.slice();
            if (root.sink)
                arr.push(root.sink);
            return arr;
        }
    }
}
