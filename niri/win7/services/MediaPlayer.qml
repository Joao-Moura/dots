pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Player de mídia (MPRIS): expõe a faixa atual e os controles de
// play/pausar, avançar e retroceder para o botão da barra de tarefas.
Singleton {
    id: root

    // Players MPRIS ativos no sistema (navegadores, spotify, mpv, …).
    readonly property var players: Mpris.players ? Mpris.players.values : []

    // Player "atual": prioriza um que esteja tocando; senão mantém o
    // anterior enquanto existir; senão o primeiro disponível.
    property var current: null

    function pickPlayer() {
        const ps = root.players;
        if (!ps || ps.length === 0) {
            root.current = null;
            return;
        }
        for (let i = 0; i < ps.length; i++) {
            if (ps[i] && ps[i].isPlaying) {
                root.current = ps[i];
                return;
            }
        }
        if (root.current && ps.indexOf(root.current) >= 0)
            return;      // nada tocando: preserva a seleção atual
        root.current = ps[0];
    }

    onPlayersChanged: pickPlayer()
    onCurrentChanged: refreshState()
    Component.onCompleted: pickPlayer()

    // O player "mais recente" (que acabou de tocar ou trocar de faixa)
    // passa a ser o atual — assim, ao abrir um vídeo novo o controle o
    // segue, mesmo que outro player (ex.: uma live) continue tocando.
    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() {
                if (modelData.isPlaying)
                    root.current = modelData;
                else
                    root.pickPlayer();
                root.refreshState();
            }
            function onTrackChanged() {
                if (modelData.isPlaying)
                    root.current = modelData;
                root.refreshState();
            }
        }
    }

    // ── Estado derivado (seguro contra player nulo) ──────────
    readonly property bool active: !!current
    readonly property bool isPlaying: active ? current.isPlaying : false

    // Áudio REALMENTE saindo? O MPRIS marca "Playing" mesmo quando o
    // vídeo está mudo/sem faixa de áudio (ex.: autoplay do YouTube);
    // o PipeWire só tem um stream audível quando há som de verdade.
    readonly property bool audible: Audio.anyAudible

    // Quando o botão/controle deve aparecer: há reprodução audível, ou
    // está pausado (para permitir retomar). Oculta o caso em que o
    // player diz "Playing" mas nada está realmente tocando.
    readonly property bool present: active && (audible || !isPlaying)
    readonly property bool canPlay: active ? current.canPlay : false
    readonly property bool canPause: active ? current.canPause : false
    readonly property bool canToggle: canPlay || canPause
    readonly property bool canNext: active ? current.canGoNext : false
    readonly property bool canPrev: active ? current.canGoPrevious : false

    readonly property string title: active ? (current.trackTitle || "") : ""
    readonly property string artist: {
        if (!active)
            return "";
        return current.trackArtist || current.trackAlbum || "";
    }
    readonly property string identity: active ? (current.identity || "") : ""

    // Capa do álbum — só imagens locais (file://|image://), igual ao
    // resto do shell: evita que o player faça o Quickshell baixar URLs
    // remotas (rastreamento / SSRF).
    readonly property string artUrl: {
        if (!active)
            return "";
        const u = current.trackArtUrl || "";
        return (u.startsWith("file://") || u.startsWith("image://")) ? u : "";
    }

    // ── Linha do tempo (posição / duração) ──────────────────
    // Atualizados imperativamente por refreshState(): o MPRIS pode não
    // reemitir length/canSeek de forma confiável ao trocar de uma faixa
    // sem duração (live) para outra com duração, então relemos tudo em
    // cada sinal relevante (e a cada segundo enquanto toca).
    property real position: 0
    property real length: 0
    property bool lengthSupported: false
    property bool canSeek: false
    readonly property bool hasTimeline: active && lengthSupported && length > 0

    // Chave da faixa atual: usada para só resetar a duração quando a
    // MÚSICA muda. Navegadores reenviam os metadados sem mpris:length no
    // meio da reprodução (zerando length a cada segundo), então travamos
    // o último valor válido até a faixa realmente trocar.
    property string _trackKey: ""

    function refreshState() {
        if (!active) {
            position = 0; length = 0; lengthSupported = false; canSeek = false;
            _trackKey = "";
            return;
        }
        position = current.position || 0;

        const key = (current.trackTitle || "") + "\n" + (current.trackArtist || "");
        if (key !== _trackKey) {        // faixa nova → recomeça a linha do tempo
            _trackKey = key;
            length = 0;
            lengthSupported = false;
            canSeek = false;
        }
        // Só aceita a duração quando o player REALMENTE a informa
        // (lengthSupported) e quando ela está à frente da posição. Sem
        // isso, current.length é um fallback que apenas acompanha o tempo
        // atual (lives/streams) — não é um tempo final real. Uma vez
        // travado um valor válido, ignora zeros/flickers até trocar a faixa.
        if (current.lengthSupported) {
            const L = current.length || 0;
            if (L > 0 && L > position + 1) {
                length = L;
                lengthSupported = true;
            }
        }
        if (current.canSeek && current.positionSupported)
            canSeek = true;
    }

    function seekFraction(f) {
        if (active && canSeek && length > 0)
            current.position = Math.max(0, Math.min(length, f * length));
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.active && root.isPlaying
        onTriggered: root.refreshState()
    }

    Connections {
        target: root.current
        ignoreUnknownSignals: true
        function onPositionChanged() { root.refreshState(); }
        function onTrackChanged() { root.refreshState(); }
        function onLengthChanged() { root.refreshState(); }
        function onLengthSupportedChanged() { root.refreshState(); }
        function onCanSeekChanged() { root.refreshState(); }
        function onPositionSupportedChanged() { root.refreshState(); }
        function onIsPlayingChanged() { root.refreshState(); }
    }

    function playPause() {
        if (active && canToggle)
            current.togglePlaying();
    }
    function next() {
        if (active && current.canGoNext)
            current.next();
    }
    function previous() {
        if (active && current.canGoPrevious)
            current.previous();
    }
}
