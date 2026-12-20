import QtQuick

// Glifo de controle (play / pause / prev / next) desenhado em Canvas
// (nítido, sem fonte de símbolos). "prev" é apenas o espelho de "next".
// sizeFactor/barFactor permitem afinar o tamanho relativo ao menor lado.
Canvas {
    id: g
    property string kind: "play"        // play | pause | prev | next
    property color fill: "#ffffff"
    property real sizeFactor: 0.24      // meia-altura do glifo (× menor lado)
    property real barFactor: 0.08       // largura das barras/traço

    onKindChanged: requestPaint()
    onFillChanged: requestPaint()
    onSizeFactorChanged: requestPaint()
    onBarFactorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    Component.onCompleted: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = g.fill;
        const cx = width / 2, cy = height / 2;
        const s = Math.min(width, height);
        const t = s * g.sizeFactor;     // meia-altura
        const bw = s * g.barFactor;     // largura das barras

        function tri(ax, ay, bx, by, px, py) {
            ctx.beginPath();
            ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.lineTo(px, py);
            ctx.closePath(); ctx.fill();
        }

        if (g.kind === "pause") {
            const gap = bw * 0.9;
            ctx.fillRect(cx - gap - bw, cy - t, bw, t * 2);
            ctx.fillRect(cx + gap, cy - t, bw, t * 2);
        } else if (g.kind === "play") {
            const pw = t * 1.1;
            tri(cx - pw * 0.5, cy - t, cx - pw * 0.5, cy + t, cx + pw * 1.0, cy);
        } else {
            // Desenha "next" (⏭); "prev" (⏮) é o espelho → inverte o contexto.
            if (g.kind === "prev") {
                ctx.translate(width, 0);
                ctx.scale(-1, 1);
            }
            const tw = t * 1.05;
            const gw = tw * 1.9 + bw * 1.4;
            const x0 = cx - gw / 2;
            tri(x0, cy - t, x0, cy + t, x0 + tw, cy);
            tri(x0 + tw * 0.9, cy - t, x0 + tw * 0.9, cy + t, x0 + tw * 1.9, cy);
            ctx.fillRect(x0 + tw * 1.9 + bw * 0.4, cy - t, bw, t * 2);
        }
    }
}
