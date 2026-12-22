pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Segue as cores que o Caelestia tira do wallpaper.
Singleton {
    id: root

    property color surface: "#1c1b1f"
    property color text: "#e6e1e5"

    function load(json: string): void {
        try {
            const c = JSON.parse(json).colours;
            if (c?.surface && c?.onSurface) {
                surface = "#" + c.surface;
                text = "#" + c.onSurface;
            }
        } catch (e) {
            console.warn("scheme.json inválido:", e);
        }
    }

    FileView {
        id: scheme

        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.load(text())
        // Na primeira sessão o arquivo ainda não existe.
        onLoadFailed: retry.start()
    }

    Timer {
        id: retry

        interval: 3000
        onTriggered: scheme.reload()
    }
}
