import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Qt5Compat.GraphicalEffects
import qs.common
import qs.services

// Mini-player no estilo clássico do Windows Media Player: capa do álbum,
// título/artista, barra de tempo e os botões glossy de retroceder,
// play/pausar e avançar.
PopupOverlay {
    id: root

    readonly property int panelW: 304
    readonly property int panelH: 344

    popupWidth: Math.round(panelW * Config.scale)
    popupHeight: Math.round(panelH * Config.scale)

    // Fração tocada (0..1) e formatação de tempo m:ss.
    readonly property real frac: MediaPlayer.hasTimeline
        ? Math.max(0, Math.min(1, MediaPlayer.position / MediaPlayer.length)) : 0

    function fmt(sec) {
        if (!isFinite(sec) || sec < 0)
            sec = 0;
        const s = Math.floor(sec % 60);
        const m = Math.floor(sec / 60);
        return m + ":" + (s < 10 ? "0" + s : s);
    }

    function openAt(item) {
        openUnder(item);
    }

    // Sem auto-fechamento: o popup permanece aberto até ser dispensado
    // (clique fora ou Esc). Assim trocar de faixa não fecha o mini-player.

    // ── Botão lateral (anterior / próximo) ───────────────────
    // Menor que o central, fundo transparente, borda #6c6d71 e um lado CÔNCAVO
    // que abraça o botão central.
    component SideButton: Item {
        id: sbtn
        property string kind: "next"    // prev | next
        property bool active: true
        signal activated()

        width: 43
        height: 24
        opacity: active ? 1 : 0.4

        readonly property real cornerR: 10
        readonly property real concaveD: 3    // profundidade do lado côncavo
        readonly property real strokeW: 1.3   // espessura da borda

        // Espelha a coordenada X para o "next" (lado côncavo na esquerda) sem
        // usar transform de escala negativa — evita assimetria de render.
        function mx(x) { return kind === "next" ? width - x : x; }
        // Cor de fundo (hover/press), compartilhada entre as formas.
        readonly property color bgFill: sbArea.pressed ? Qt.rgba(1, 1, 1, 0.20)
            : (sbArea.containsMouse ? Qt.rgba(1, 1, 1, 0.13) : "transparent")

        // Sombra externa do botão (segue o contorno + glifo).
        // autoPaddingEnabled expande a área de desenho para não cortar.
        // layer.samples → MSAA no FBO do layer, evita o serrilhado da Shape.
        layer.enabled: true
        layer.samples: 8
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.6)
            shadowBlur: 0.45
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 2
            autoPaddingEnabled: true
        }

        // Outros kinds (fallback): retângulo arredondado.
        Rectangle {
            visible: sbtn.kind !== "prev" && sbtn.kind !== "next"
            anchors.fill: parent
            radius: sbtn.cornerR
            antialiasing: true
            color: sbtn.bgFill
            border.width: sbtn.strokeW
            border.color: Theme.mediaCtrlBorder
        }

        // Forma com um lado CÔNCAVO que abraça o botão central:
        //  • prev: lado direito côncavo;
        //  • next: espelhado (lado esquerdo côncavo).
        Shape {
            visible: sbtn.kind === "prev" || sbtn.kind === "next"
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.mediaCtrlBorder
                strokeWidth: sbtn.strokeW
                fillColor: sbtn.bgFill
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                startX: sbtn.mx(sbtn.cornerR)
                startY: 0
                // topo
                PathLine { x: sbtn.mx(sbtn.width); y: 0 }
                // lado interno CÔNCAVO (bojo para longe do centro)
                PathQuad { controlX: sbtn.mx(sbtn.width - 2 * sbtn.concaveD); controlY: sbtn.height / 2; x: sbtn.mx(sbtn.width); y: sbtn.height }
                // base
                PathLine { x: sbtn.mx(sbtn.cornerR); y: sbtn.height }
                // canto inferior externo
                PathQuad { controlX: sbtn.mx(0); controlY: sbtn.height; x: sbtn.mx(0); y: sbtn.height - sbtn.cornerR }
                // lado externo
                PathLine { x: sbtn.mx(0); y: sbtn.cornerR }
                // canto superior externo
                PathQuad { controlX: sbtn.mx(0); controlY: 0; x: sbtn.mx(sbtn.cornerR); y: 0 }
            }
        }

        Glyph {
            anchors.fill: parent
            kind: sbtn.kind
            fill: "#cfd6e2"
            sizeFactor: 0.26
            barFactor: 0.07
        }

        MouseArea {
            id: sbArea
            anchors.fill: parent
            enabled: sbtn.active
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sbtn.activated()
        }
    }

    LightPanel {
        x: root.panelX
        y: root.panelY
        width: root.panelW
        height: root.panelH
        scale: Config.scale
        transformOrigin: Item.TopLeft

        // Fundo "Now Playing" do WMP: preto nas bordas → azul escuro no
        // centro → preto, dando o brilho azulado por trás da capa.
        border.color: "#05070c"
        gradient: Gradient {
            GradientStop { position: 0.00; color: "#020409" }
            GradientStop { position: 0.50; color: "#153b73" }
            GradientStop { position: 1.00; color: "#020409" }
        }

        // Título / artista / aplicativo (topo, texto claro sobre o fundo escuro)
        Column {
            id: header
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            y: 12
            spacing: 2

            MarqueeText {
                width: parent.width
                // Só anima com o popup aberto; ao fechar, para e reseta.
                active: root.visible
                text: MediaPlayer.title || "Nada tocando"
                pixelSize: Config.fontLarge
                bold: true
                color: "#ffffff"
            }
            WText {
                width: parent.width
                visible: MediaPlayer.artist !== ""
                text: MediaPlayer.artist
                font.pixelSize: Config.fontBody
                color: "#c7d6ea"
                elide: Text.ElideRight
            }
        }

        // Capa do álbum centralizada (ou placeholder com nota musical).
        Rectangle {
            id: art
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: header.bottom
            anchors.topMargin: 12
            width: 196
            height: 196
            radius: 3
            color: "#0a1526"
            border.width: 1
            border.color: "#3a5a86"

            Image {
                anchors.fill: parent
                anchors.margins: 1
                visible: MediaPlayer.artUrl !== ""
                source: MediaPlayer.artUrl
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
            }
            WText {
                anchors.centerIn: parent
                visible: MediaPlayer.artUrl === ""
                text: "♪"
                font.pixelSize: 64
                color: "#5e7bb0"
            }
        }

        // Barra de tempo: [m:ss] ===========o======= [m:ss]
        Item {
            id: seek
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            anchors.top: art.bottom
            anchors.topMargin: 12
            height: 14

            WText {
                id: tCur
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.fmt(MediaPlayer.position)
                font.pixelSize: Config.fontSmall
                color: "#a9bcd8"
            }
            WText {
                id: tTot
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                // "--:--" quando o player não informa duração (ex.: rádio/stream ao vivo).
                text: MediaPlayer.hasTimeline ? root.fmt(MediaPlayer.length) : "--:--"
                font.pixelSize: Config.fontSmall
                color: "#a9bcd8"
            }

            AeroSlider {
                id: bar
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: tCur.right
                anchors.leftMargin: 7
                anchors.right: tTot.left
                anchors.rightMargin: 7
                height: parent.height
                value: root.frac
                handleVisible: MediaPlayer.canSeek
                enabled: MediaPlayer.canSeek
                hitMargin: 4
                onMoved: v => MediaPlayer.seekFraction(v)
            }
        }

        // Faixa de fundo ligando o botão da esquerda ao da direita, passando
        // por baixo de todos os botões (declarada antes da Row → fica atrás).
        Rectangle {
            anchors.left: controls.left
            anchors.leftMargin: -17
            anchors.right: controls.right
            anchors.rightMargin: -17
            anchors.verticalCenter: controls.verticalCenter
            height: 36
            radius: 60
            antialiasing: true
            color: Theme.mediaTrayBg

            // Sombra interna (dá a sensação de rebaixo).
            layer.enabled: true
            layer.effect: InnerShadow {
                radius: 5
                samples: 11
                horizontalOffset: 1
                verticalOffset: 1
                color: Qt.rgba(0, 0, 0, 0.75)
            }
        }

        // Controles: anterior · play/pausar · próximo.
        Row {
            id: controls
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            // spacing negativo (≈ -concaveD) → o lado côncavo dos laterais
            // encosta no círculo do central, deixando só o anel (margem) visível.
            spacing: -3

            SideButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "prev"
                active: MediaPlayer.canPrev
                onActivated: MediaPlayer.previous()
            }

            CenterButton {
                anchors.verticalCenter: parent.verticalCenter
            }

            SideButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "next"
                active: MediaPlayer.canNext
                onActivated: MediaPlayer.next()
            }
        }
    }
}
