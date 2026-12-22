import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

// Fica invisível na barra do topo; só abre a janela do dock. Precisa rodar
// dentro do Plasma porque o KWin só mostra a lista de janelas a ele.
PlasmoidItem {
    Plasmoid.status: PlasmaCore.Types.HiddenStatus
    preferredRepresentation: fullRepresentation

    fullRepresentation: Item {
        Layout.minimumWidth: 0
        Layout.preferredWidth: 0
        Layout.maximumWidth: 0
    }

    Dock {
        onLaunchpadRequested: launchpad.toggle()
    }

    Launchpad {
        id: launchpad
    }
}
