pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Qt.labs.folderlistmodel
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

// Duas janelas de tamanho fixo: esta só desenha e deixa os cliques passarem;
// "input" recebe o mouse e tem só a altura do dock. Uma janela única teria de
// crescer com a ampliação, e o dock piscaria com o mouse parado.
Window {
    id: win

    signal launchpadRequested

    readonly property int iconSize: Plasmoid.configuration.iconSize
    readonly property real maxZoom: Plasmoid.configuration.zoomPercent / 100
    readonly property int gap: 6
    readonly property int pad: 6
    readonly property int dotSpace: 5
    readonly property int margin: 6
    readonly property int panelHeight: iconSize + pad * 2 + dotSpace
    readonly property real reach: iconSize * 3        // alcance da ampliação
    readonly property real restWidth: (tasks.count + 2) * (iconSize + gap) + gap + 1
    readonly property real growth: (maxZoom - 1) * iconSize * reach / (iconSize + gap)
    // 0 em repouso, 1 com o mouse no dock
    property real strength: area.inside ? 1 : 0
    property real mouse: 0

    // Tamanho do ícone de índice i. Usa posições de repouso: as reais mudam
    // com a ampliação, e isso criaria um ciclo.
    function zoomAt(index: int): real {
        const center = gap + index * (iconSize + gap) + iconSize / 2 + (index > tasks.count ? 1 + gap : 0);
        const d = Math.abs(mouse - center);
        return d < reach ? 1 + (maxZoom - 1) * strength * (1 + Math.cos(Math.PI * d / reach)) / 2 : 1;
    }

    visible: true
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput
    width: restWidth + growth + 160
    height: margin + panelHeight + iconSize * maxZoom + 44

    LayerShell.Window.scope: "macdock"
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.anchors: LayerShell.Window.AnchorBottom
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone

    Behavior on strength {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    TaskManager.TasksModel {
        id: tasks

        launchInPlace: true
        separateLaunchers: false
        groupInline: false
        groupMode: TaskManager.TasksModel.GroupApplications
        groupingWindowTasksThreshold: -1
        sortMode: TaskManager.TasksModel.SortManual
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
        Component.onCompleted: launcherList = Plasmoid.configuration.launchers
        onLauncherListChanged: Plasmoid.configuration.launchers = launcherList
    }

    FolderListModel {
        id: trash

        folder: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/Trash/files"
        showDirs: true
        showHidden: true
        showDotAndDotDot: false
    }

    Rectangle {
        id: panel

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: win.margin
        width: row.width + win.gap * 2
        height: win.panelHeight
        radius: 16
        color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.3)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.35)
    }

    Row {
        id: row

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: win.margin + win.pad + win.dotSpace
        spacing: win.gap

        DockIcon {
            hovered: area.current === this
            pressed: hovered && area.pressed
            iconSize: win.iconSize
            maxZoom: win.maxZoom
            zoom: win.zoomAt(0)
            source: "view-app-grid"
            label: "Launchpad"
            onClicked: win.launchpadRequested()
        }

        Repeater {
            model: tasks

            TaskIcon {
                required property int index

                tasksModel: tasks
                hovered: area.current === this
                pressed: hovered && area.pressed
                row: index
                iconSize: win.iconSize
                maxZoom: win.maxZoom
                zoom: win.zoomAt(index + 1)
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: 1
            height: win.iconSize
            color: Qt.alpha(Kirigami.Theme.textColor, 0.3)
        }

        DockIcon {
            hovered: area.current === this
            pressed: hovered && area.pressed
            iconSize: win.iconSize
            maxZoom: win.maxZoom
            zoom: win.zoomAt(tasks.count + 1)
            source: trash.count > 0 ? "user-trash-full" : "user-trash"
            label: "Lixeira"
            onClicked: Qt.openUrlExternally("trash:/")
        }
    }

    Window {
        id: input

        visible: true
        color: "transparent"
        flags: Qt.FramelessWindowHint
        width: win.width
        height: win.margin + win.panelHeight

        LayerShell.Window.scope: "macdock-input"
        LayerShell.Window.layer: LayerShell.Window.LayerTop
        LayerShell.Window.anchors: LayerShell.Window.AnchorBottom
        LayerShell.Window.exclusionZone: win.panelHeight + win.margin
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone

        // Onde o menu do botão direito aparece
        Item {
            id: menuAnchor

            width: win.iconSize
            height: parent.height
        }

        MouseArea {
            id: area

            // As bordas da janela, fora do dock, não contam.
            readonly property bool inside: containsMouse && Math.abs(mouseX - width / 2) < (win.restWidth + win.growth * win.strength) / 2
            readonly property DockIcon current: inside ? iconAt(mouseX, row.width) : null

            // O segundo argumento só refaz a conta quando os ícones mudam de tamanho.
            function iconAt(x: real, rowWidth: real): DockIcon {
                for (const item of row.children) {
                    const left = row.x + item.x - win.gap / 2;
                    if (item instanceof DockIcon && x >= left && x < left + item.width + win.gap)
                        return item;
                }
                return null;
            }

            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onPositionChanged: event => win.mouse = win.restWidth / 2 + (event.x - width / 2) * win.restWidth / (win.restWidth + win.growth)
            onClicked: event => {
                const icon = current;
                if (!icon)
                    return;
                if (event.button === Qt.RightButton) {
                    menuAnchor.x = row.x + icon.x;
                    icon.menuRequested(menuAnchor);
                } else if (event.button === Qt.MiddleButton) {
                    icon.middleClicked();
                } else {
                    icon.clicked();
                }
            }
        }
    }
}
