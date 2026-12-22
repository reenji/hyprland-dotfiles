pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland

// Lista do dock: menu, apps fixos, separador e os demais apps abertos.
Singleton {
    id: root

    // Nomes dos arquivos .desktop. Edite aqui para mudar os apps fixos.
    readonly property list<string> pinned: ["org.kde.dolphin", "firefox", "kitty", "systemsettings"]

    readonly property var windows: {
        const map = {};
        for (const w of ToplevelManager.toplevels.values) {
            const id = idFor(w.appId);
            if (id)
                map[id] = [...(map[id] ?? []), w];
        }
        return map;
    }

    readonly property list<string> items: {
        const others = Object.keys(windows).filter(id => !pinned.includes(id));
        return [":menu", ...pinned, ...(others.length ? [":separator", ...others] : [])];
    }

    // Os .desktop carregam depois do dock: ler "applications" faz quem chama
    // estas funções ser recalculado quando a lista chega.
    function entryFor(id: string): DesktopEntry {
        return DesktopEntries.applications.values.length ? DesktopEntries.byId(id) : null;
    }

    function idFor(appId: string): string {
        if (!appId || !DesktopEntries.applications.values.length)
            return appId;
        return DesktopEntries.heuristicLookup(appId)?.id ?? appId;
    }

    function launch(id: string): void {
        entryFor(id)?.execute();
    }

    // Abre o app, foca a janela dele ou passa para a próxima.
    function activate(id: string): void {
        const wins = windows[id] ?? [];
        if (wins.length === 0) {
            launch(id);
            return;
        }
        wins[(wins.findIndex(w => w.activated) + 1) % wins.length].activate();
    }
}
