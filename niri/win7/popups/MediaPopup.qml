import QtQuick
import qs.common
import qs.services

// Mini-player no estilo clássico do Windows Media Player: capa do álbum,
// título/artista, barra de tempo e os botões glossy de retroceder,
// play/pausar e avançar.
PopupOverlay {
    id: root

    readonly property int panelW: 292
    readonly property int panelH: 152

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
        const p = item.mapToItem(null, 0, 0);
        popupX = p.x + item.width / 2 - popupWidth / 2;
        visible = true;
    }

    // Fecha sozinho se deixar de haver reprodução real enquanto aberto.
    Connections {
        target: MediaPlayer
        function onPresentChanged() {
            if (!MediaPlayer.present)
                root.visible = false;
        }
    }

    // ── Botão de controle glossy (estilo WMP/Aero) ───────────
    // Laterais em pílula prata-azul; central (primary) em círculo azul.
    // Glifos (▶ ⏸ ⏮ ⏭) desenhados em Canvas (nítidos, sem fonte de símbolos).
    component CtrlButton: Item {
        id: btn
        property string kind: "play"    // prev | next | play | pause
        property bool primary: false
        property bool active: true
        signal activated()

        readonly property real dia: 42
        implicitWidth: primary ? dia : 48
        implicitHeight: primary ? dia : 28
        opacity: active ? 1 : 0.4

        // Anel/borda escura: círculo/pílula PREENCHIDO (AA limpo, sem o
        // "cap" serrilhado que a propriedade border gera no topo/base).
        Rectangle {
            id: ring
            anchors.fill: parent
            radius: btn.primary ? width / 2 : height / 2
            antialiasing: true
            color: !btn.active ? "#9aacc4"
                : (area.containsMouse ? (btn.primary ? "#1f4a86" : "#3f6aa0")
                   : (btn.primary ? "#1f4a86" : "#5e7aa3"))
        }

        // Face com gradiente, 1px menor que o anel.
        Rectangle {
            id: face
            anchors.centerIn: parent
            width: parent.width - 2
            height: parent.height - 2
            radius: btn.primary ? width / 2 : height / 2
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.00; color: btn.primary ? "#a6d0f7" : "#f6fbff" }
                GradientStop { position: 0.47; color: btn.primary ? "#5fa0e6" : "#dcebfa" }
                GradientStop { position: 0.50; color: btn.primary ? "#3f86d8" : "#c3ddf4" }
                GradientStop { position: 1.00; color: btn.primary ? "#2f73c6" : "#dcecfb" }
            }

            // Brilho superior (meniscus Aero), contido dentro da face.
            Rectangle {
                anchors.top: parent.top
                anchors.topMargin: btn.primary ? 4 : 2
                anchors.horizontalCenter: parent.horizontalCenter
                width: btn.primary ? parent.width * 0.6 : parent.width - 4
                height: parent.height * (btn.primary ? 0.40 : 0.44)
                radius: height / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, btn.primary ? 0.55 : 0.75) }
                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
                }
            }

            // Realce ao passar o mouse / escurece ao pressionar.
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                antialiasing: true
                color: area.pressed ? Qt.rgba(0, 0, 0, 0.16)
                    : (area.containsMouse ? Qt.rgba(1, 1, 1, 0.22) : "transparent")
            }
        }

        Canvas {
            id: glyph
            anchors.fill: parent
            readonly property color col: btn.primary ? "#ffffff" : "#214f8c"
            onColChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            Component.onCompleted: requestPaint()
            Connections {
                target: btn
                function onKindChanged() { glyph.requestPaint(); }
            }
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = col;
                const cx = width / 2;
                const cy = height / 2;
                const s = Math.min(width, height);
                const t = s * 0.20;       // meia-altura dos triângulos
                const tw = t * 1.05;      // largura de um triângulo
                const bw = s * 0.075;     // largura das barras

                function tri(ax, ay, bx, by, px, py) {
                    ctx.beginPath();
                    ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.lineTo(px, py);
                    ctx.closePath(); ctx.fill();
                }

                if (btn.kind === "pause") {
                    const bh = t * 2.0;
                    const gap = bw * 0.8;
                    ctx.fillRect(cx - gap - bw, cy - bh / 2, bw, bh);
                    ctx.fillRect(cx + gap, cy - bh / 2, bw, bh);
                } else if (btn.kind === "play") {
                    tri(cx - tw * 0.65, cy - t, cx - tw * 0.65, cy + t, cx + tw * 0.95, cy);
                } else if (btn.kind === "next") {
                    const gw = tw * 1.9 + bw * 1.4;
                    const x0 = cx - gw / 2;
                    tri(x0, cy - t, x0, cy + t, x0 + tw, cy);
                    tri(x0 + tw * 0.9, cy - t, x0 + tw * 0.9, cy + t, x0 + tw * 1.9, cy);
                    ctx.fillRect(x0 + tw * 1.9 + bw * 0.4, cy - t, bw, t * 2);
                } else if (btn.kind === "prev") {
                    const gw = tw * 1.9 + bw * 1.4;
                    const x1 = cx + gw / 2;
                    tri(x1, cy - t, x1, cy + t, x1 - tw, cy);
                    tri(x1 - tw * 0.9, cy - t, x1 - tw * 0.9, cy + t, x1 - tw * 1.9, cy);
                    ctx.fillRect(x1 - tw * 1.9 - bw * 1.4, cy - t, bw, t * 2);
                }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            enabled: btn.active
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.activated()
        }
    }

    LightPanel {
        x: root.panelX
        y: root.panelY
        width: root.panelW
        height: root.panelH
        scale: Config.scale
        transformOrigin: Item.TopLeft

        // Capa do álbum (ou placeholder com nota musical).
        Rectangle {
            id: art
            x: 12
            y: 12
            width: 56
            height: 56
            radius: 3
            color: "#e8eef7"
            border.width: 1
            border.color: Theme.lightBorder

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
                font.pixelSize: 26
                color: "#8aa0bd"
            }
        }

        // Título / artista / aplicativo
        Column {
            anchors.left: art.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 14
            spacing: 2

            WText {
                width: parent.width
                text: MediaPlayer.title || "Nada tocando"
                font.pixelSize: Config.fontLarge
                font.bold: true
                color: Theme.headerText
                elide: Text.ElideRight
            }
            WText {
                width: parent.width
                visible: MediaPlayer.artist !== ""
                text: MediaPlayer.artist
                font.pixelSize: Config.fontBody
                color: Theme.text
                elide: Text.ElideRight
            }
            WText {
                width: parent.width
                visible: MediaPlayer.identity !== ""
                text: MediaPlayer.identity
                font.pixelSize: Config.fontSmall
                color: Theme.textDim
                elide: Text.ElideRight
            }
        }

        // Barra de tempo: [m:ss] ===========o======= [m:ss]
        Item {
            id: seek
            x: 14
            width: parent.width - 28
            y: 80
            height: 14

            WText {
                id: tCur
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.fmt(MediaPlayer.position)
                font.pixelSize: Config.fontSmall
                color: Theme.textDim
            }
            WText {
                id: tTot
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                // "--:--" quando o player não informa duração (ex.: rádio/stream ao vivo).
                text: MediaPlayer.hasTimeline ? root.fmt(MediaPlayer.length) : "--:--"
                font.pixelSize: Config.fontSmall
                color: Theme.textDim
            }

            Item {
                id: bar
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: tCur.right
                anchors.leftMargin: 7
                anchors.right: tTot.left
                anchors.rightMargin: 7
                height: parent.height

                Rectangle {
                    id: track
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 5
                    radius: 2
                    color: "#d5dce6"
                    border.color: "#8796ad"
                }
                Rectangle {
                    anchors.verticalCenter: track.verticalCenter
                    anchors.left: track.left
                    width: track.width * root.frac
                    height: 5
                    radius: 2
                    color: "#3c7fd1"
                }
                Rectangle {
                    id: knob
                    width: 9
                    height: 13
                    radius: 2
                    anchors.verticalCenter: track.verticalCenter
                    x: Math.max(0, Math.min(bar.width - width, root.frac * bar.width - width / 2))
                    border.color: "#6f86a6"
                    visible: MediaPlayer.canSeek
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#ffffff" }
                        GradientStop { position: 1.0; color: "#cfdcec" }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.topMargin: -4
                    anchors.bottomMargin: -4
                    enabled: MediaPlayer.canSeek
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    function seekFrom(x) {
                        MediaPlayer.seekFraction(Math.max(0, Math.min(1, x / width)));
                    }
                    onPressed: mouse => seekFrom(mouse.x)
                    onPositionChanged: mouse => { if (pressed) seekFrom(mouse.x); }
                }
            }
        }

        // Controles: retroceder · play/pausar · avançar
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            spacing: 12

            CtrlButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "prev"
                active: MediaPlayer.canPrev
                onActivated: MediaPlayer.previous()
            }
            CtrlButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: MediaPlayer.isPlaying ? "pause" : "play"
                primary: true
                active: MediaPlayer.canToggle
                onActivated: MediaPlayer.playPause()
            }
            CtrlButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "next"
                active: MediaPlayer.canNext
                onActivated: MediaPlayer.next()
            }
        }
    }
}
