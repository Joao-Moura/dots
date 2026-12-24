import QtQuick

// Glifo de controle (play / pause / prev / next) desenhado em Canvas
// (nítido, sem fonte de símbolos). "prev" é apenas o espelho de "next".
// sizeFactor/barFactor permitem afinar o tamanho relativo ao menor lado.
Canvas {
    id: g
    property string kind: "play"        // play | pause | prev | next | loop | loopOne | list | search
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
        } else if (g.kind === "loop" || g.kind === "loopOne") {
            // Seta circular (replay): arco quase completo com uma abertura no
            // topo e uma ponta de seta onde o traço termina. "loopOne" (repetir
            // a faixa) acrescenta um "1" no centro.
            const r = t * 0.95;
            const lw = Math.max(1.3, bw * 1.2);
            ctx.strokeStyle = g.fill;
            ctx.lineWidth = lw;
            ctx.lineCap = "round";
            const gap = 0.9;                 // meia-abertura (rad) no topo
            const a0 = -Math.PI / 2 + gap;   // logo à direita do topo
            const a1 = 3 * Math.PI / 2 - gap; // dá a volta até a esquerda do topo
            ctx.beginPath();
            ctx.arc(cx, cy, r, a0, a1, false);
            ctx.stroke();
            // Ponta da seta no fim do arco, apontando na direção do movimento.
            const ex = cx + r * Math.cos(a1);
            const ey = cy + r * Math.sin(a1);
            const dx = -Math.sin(a1), dy = Math.cos(a1);   // tangente (sentido do traço)
            const px = -dy, py = dx;                        // perpendicular
            const ah = t * 0.78;                            // comprimento da ponta
            const aw = t * 0.52;                            // meia-largura da base
            tri(ex + dx * ah, ey + dy * ah,
                ex + px * aw, ey + py * aw,
                ex - px * aw, ey - py * aw);
            // "1" central para "repetir a faixa".
            if (g.kind === "loopOne") {
                ctx.fillStyle = g.fill;
                ctx.font = "bold " + (t * 1.15) + "px sans-serif";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.fillText("1", cx, cy + t * 0.04);
            }
        } else if (g.kind === "list") {
            // Três barras horizontais (menu / lista de players).
            const lw = Math.max(1.4, bw * 1.2);
            const hw = t * 0.95;             // meia-largura das barras
            const vg = t * 0.72;             // espaçamento vertical entre barras
            ctx.strokeStyle = g.fill;
            ctx.lineWidth = lw;
            ctx.lineCap = "round";
            for (let i = -1; i <= 1; i++) {
                const y = cy + i * vg;
                ctx.beginPath();
                ctx.moveTo(cx - hw, y);
                ctx.lineTo(cx + hw, y);
                ctx.stroke();
            }
        } else if (g.kind === "search") {
            // Lupa: lente (círculo) em cima-à-direita e cabo saindo a 45°
            // para baixo-à-esquerda.
            const lw = Math.max(1.3, bw * 1.3);
            ctx.strokeStyle = g.fill;
            ctx.lineWidth = lw;
            ctx.lineCap = "round";
            const r = t * 0.72;             // raio da lente
            const lx = cx + t * 0.24;       // centro da lente (desloca p/ cima-dir.)
            const ly = cy - t * 0.24;
            ctx.beginPath();
            ctx.arc(lx, ly, r, 0, Math.PI * 2);
            ctx.stroke();
            // Cabo: da borda inferior-esquerda da lente para fora.
            const a = 3 * Math.PI / 4;
            const hx = lx + r * Math.cos(a);
            const hy = ly + r * Math.sin(a);
            const hLen = t * 1.05;
            ctx.beginPath();
            ctx.moveTo(hx, hy);
            ctx.lineTo(hx + hLen * Math.cos(a), hy + hLen * Math.sin(a));
            ctx.stroke();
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
