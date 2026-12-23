import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

// Invisible in the top bar; it only opens the dock window. It has to run inside
// Plasma because KWin shows the window list only to it.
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
