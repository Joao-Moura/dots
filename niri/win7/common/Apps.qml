pragma Singleton
import QtQuick
import Quickshell

// Utilitários de aplicativos (.desktop), ícones e texto seguro.
Singleton {
    id: root

    // Todos os apps visíveis, em ordem alfabética.
    readonly property var all: {
        const list = [];
        const vals = DesktopEntries.applications.values;
        for (let i = 0; i < vals.length; i++) {
            const e = vals[i];
            if (e && !e.noDisplay)
                list.push(e);
        }
        list.sort((a, b) => (a.name || "").localeCompare(b.name || ""));
        return list;
    }

    function entryFor(id) {
        if (!id)
            return null;
        let e = DesktopEntries.byId(id);
        if (!e)
            e = DesktopEntries.byId(id.toLowerCase());
        if (!e && typeof DesktopEntries.heuristicLookup === "function")
            e = DesktopEntries.heuristicLookup(id);
        return e || null;
    }

    function iconPath(name, fallback) {
        const fb = fallback || "application-x-executable";
        if (!name)
            return Quickshell.iconPath(fb, true);
        if (name.startsWith("file://") || name.startsWith("image://"))
            return name;
        if (name.startsWith("/"))
            return "file://" + name;
        return Quickshell.iconPath(name, fb);
    }

    function iconFor(appId) {
        const e = entryFor(appId);
        return iconPath(e && e.icon ? e.icon : (appId || "").toLowerCase());
    }

    function iconForEntry(e) {
        return iconPath(e ? e.icon : "");
    }

    // Melhor ícone para um stream de áudio (mixer). Tenta, em ordem:
    // ícone explícito do stream → .desktop pelo id/nome/binário do app.
    // Retorna "" se nada casar (o chamador aplica um fallback).
    function iconForStream(props) {
        if (!props)
            return "";
        const explicit = props["application.icon-name"] || props["media.icon-name"];
        if (explicit)
            return iconPath(explicit);
        const hints = [props["application.id"], props["application.name"],
                       props["application.process.binary"], props["node.name"]];
        for (let i = 0; i < hints.length; i++) {
            if (!hints[i])
                continue;
            const base = String(hints[i]).toLowerCase().trim();
            // "zen-bin" → "zen"; "google chrome" → "google"
            const cands = [base, base.replace(/[-_. ]?bin$/, ""), base.split(/\s+/)[0]];
            for (let j = 0; j < cands.length; j++) {
                const e = entryFor(cands[j]);
                if (e && e.icon)
                    return iconForEntry(e);
            }
        }
        return "";
    }

    // Executa via DesktopEntry (sem shell, sem interpolação de strings).
    function launch(e) {
        if (e)
            e.execute();
    }

    // Só aceita imagens locais: evita que uma notificação faça o shell
    // baixar URLs remotas (rastreamento / SSRF).
    function safeImage(src) {
        if (!src)
            return "";
        if (src.startsWith("/"))
            return "file://" + src;
        if (src.startsWith("file://") || src.startsWith("image://"))
            return src;
        return "";
    }

    // Remove marcação de texto vindo de terceiros (notificações).
    // O resultado ainda é exibido com Text.PlainText.
    function stripMarkup(s) {
        return (s || "").replace(/<[^>]*>/g, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"").replace(/&#39;/g, "'")
            .replace(/&amp;/g, "&");
    }

    function search(q) {
        q = (q || "").trim().toLowerCase();
        if (q === "")
            return [];
        const scored = [];
        for (const e of root.all) {
            const name = (e.name || "").toLowerCase();
            let s = -1;
            if (name.startsWith(q))
                s = 0;
            else if (name.includes(q))
                s = 1;
            else if ((e.genericName || "").toLowerCase().includes(q))
                s = 2;
            else if (Array.from(e.keywords || []).some(k => k.toLowerCase().includes(q)))
                s = 3;
            else if ((e.comment || "").toLowerCase().includes(q))
                s = 4;
            if (s >= 0)
                scored.push({ e: e, s: s });
        }
        scored.sort((a, b) => a.s - b.s || (a.e.name || "").localeCompare(b.e.name || ""));
        return scored.slice(0, 14).map(x => x.e);
    }
}
