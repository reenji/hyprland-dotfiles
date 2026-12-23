import QtQuick
import org.kde.plasma.extras as PlasmaExtras
import org.kde.taskmanager as TaskManager

DockIcon {
    id: root

    required property var model
    required property TaskManager.TasksModel tasksModel
    property int row

    readonly property var modelIndex: tasksModel.makeModelIndex(row)
    readonly property bool isWindow: model.IsWindow === true || model.IsGroupParent === true
    readonly property url launcher: model.LauncherUrlWithoutIcon ?? ""

    // Next window of the group, starting from the active one.
    function activateGroup(): void {
        let next = 0;
        for (let i = 0; i < model.ChildCount; i++) {
            if (tasksModel.data(tasksModel.makeModelIndex(row, i), TaskManager.AbstractTasksModel.IsActive))
                next = (i + 1) % model.ChildCount;
        }
        tasksModel.requestActivate(tasksModel.makeModelIndex(row, next));
    }

    // Tells KWin where the window "pours" into when minimized.
    function publishGeometry(): void {
        if (!isWindow || !Window.window)
            return;
        const p = mapToItem(null, 0, height - iconSize);
        tasksModel.requestPublishDelegateGeometry(modelIndex, Qt.rect(p.x, p.y, iconSize, iconSize), root);
    }

    source: model.decoration
    label: (isWindow || model.IsLauncher ? model.AppName : "") || model.display || ""
    open: isWindow
    bouncing: model.IsStartup === true || model.IsDemandingAttention === true

    onClicked: {
        if (model.IsGroupParent)
            activateGroup();
        else
            tasksModel.requestActivate(modelIndex);
    }
    onMiddleClicked: tasksModel.requestNewInstance(modelIndex)
    onMenuRequested: anchor => {
        menu.visualParent = anchor;
        menu.openRelative();
    }
    onIsWindowChanged: publish.restart()
    onXChanged: if (zoom === 1) publish.restart()
    Component.onCompleted: publish.restart()

    Timer {
        id: publish

        interval: 300
        onTriggered: root.publishGeometry()
    }

    PlasmaExtras.Menu {
        id: menu

        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup

        PlasmaExtras.MenuItem {
            text: "New Window"
            icon: "window-new"
            onClicked: root.tasksModel.requestNewInstance(root.modelIndex)
        }
        PlasmaExtras.MenuItem {
            readonly property bool pinned: root.tasksModel.launcherPosition(root.launcher) !== -1

            text: pinned ? "Remove from Dock" : "Keep in Dock"
            icon: pinned ? "window-unpin" : "window-pin"
            onClicked: {
                if (pinned)
                    root.tasksModel.requestRemoveLauncher(root.launcher);
                else
                    root.tasksModel.requestAddLauncher(root.launcher);
            }
        }
        PlasmaExtras.MenuItem {
            text: "Quit"
            icon: "window-close"
            visible: root.isWindow
            onClicked: root.tasksModel.requestClose(root.modelIndex)
        }
    }
}
