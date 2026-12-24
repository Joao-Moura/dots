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

    // ── Repetição (loop / replay) ────────────────────────────
    // O MPRIS expõe LoopStatus = None | Track | Playlist. Para o botão
    // de "replay" tratamos como liga/desliga: ligado = Track (repete a
    // faixa atual). loopActive também considera Playlist como "ligado".
    readonly property bool loopSupported: active ? current.loopSupported : false
    readonly property int loopState: active ? current.loopState : MprisLoopState.None
    readonly property bool loopActive: active && loopState !== MprisLoopState.None
    readonly property bool loopOne: active && loopState === MprisLoopState.Track

    readonly property string title: active ? (current.trackTitle || "") : ""
    readonly property string artist: {
        if (!active)
            return "";
        return current.trackArtist || current.trackAlbum || "";
    }
    readonly property string identity: active ? (current.identity || "") : ""

    // Capa do álbum. Imagens locais (file://|image://) são sempre aceitas.
    // Imagens remotas só são buscadas de hosts HTTPS confiáveis (allowlist:
    // CDN do Spotify) — assim o Spotify mostra a capa sem deixar um player
    // qualquer fazer o Quickshell baixar URLs arbitrárias (rastreamento / SSRF).
    readonly property var trustedArtHostSuffixes: [".scdn.co"]

    readonly property string artUrl: {
        if (!active)
            return "";
        let u = current.trackArtUrl || "";
        if (u.startsWith("file://") || u.startsWith("image://"))
            return u;
        // Legado: o Spotify às vezes informa open.spotify.com/image/<id>,
        // cuja capa real mora no CDN i.scdn.co/image/<id>.
        if (u.startsWith("https://open.spotify.com/image/"))
            u = "https://i.scdn.co/image/" + u.slice("https://open.spotify.com/image/".length);
        if (u.startsWith("https://") && isTrustedArtHost(u))
            return u;
        return "";
    }

    // Host confiável para capa remota? Só HTTPS, comparado contra a allowlist.
    function isTrustedArtHost(url) {
        const host = artHost(url);
        for (let i = 0; i < trustedArtHostSuffixes.length; i++) {
            const suf = trustedArtHostSuffixes[i];
            if (host === suf.slice(1) || host.endsWith(suf))
                return true;
        }
        return false;
    }

    // Extrai o host de uma URL https:// sem depender de URL() (ausente no
    // motor JS do QML). Descarta userinfo (user@) e porta, e para a
    // autoridade no primeiro / \ ? ou # — evita bypass tipo
    // https://i.scdn.co@evil.com/ ou https://scdn.co.evil.com/.
    function artHost(url) {
        let s = url.slice(url.indexOf("://") + 3);
        let end = s.length;
        const delims = ["/", "\\", "?", "#"];
        for (let i = 0; i < delims.length; i++) {
            const k = s.indexOf(delims[i]);
            if (k >= 0 && k < end)
                end = k;
        }
        let auth = s.slice(0, end);
        const at = auth.lastIndexOf("@");     // descarta userinfo
        if (at >= 0)
            auth = auth.slice(at + 1);
        const colon = auth.indexOf(":");      // descarta porta
        if (colon >= 0)
            auth = auth.slice(0, colon);
        return auth.toLowerCase();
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

    // Cicla a repetição como o Spotify: None → Playlist (repete tudo) →
    // Track (repete a faixa) → None.
    function cycleLoop() {
        if (!active || !current.loopSupported)
            return;
        switch (current.loopState) {
        case MprisLoopState.None:     current.loopState = MprisLoopState.Playlist; break;
        case MprisLoopState.Playlist: current.loopState = MprisLoopState.Track;    break;
        default:                      current.loopState = MprisLoopState.None;     break;
        }
    }

    // Escolhe manualmente qual player o popup mostra/controla. A seleção
    // vale até outro player começar a tocar (ver Instantiator acima).
    function selectPlayer(p) {
        if (p)
            current = p;
    }

    // Rótulo amigável do player para o menu de seleção.
    function playerLabel(p) {
        if (!p)
            return "";
        return p.identity || p.desktopEntry || p.trackTitle || "Player";
    }
}
