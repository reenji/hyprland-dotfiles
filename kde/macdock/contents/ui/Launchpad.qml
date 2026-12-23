pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.layershell as LayerShell
import org.kde.plasma.private.kicker as Kicker

// Todos os apps em tela cheia, com busca.
Window {
    id: win

    property bool shown: false

    function toggle(): void {
        if (!shown) {
            search.clear();
            grid.currentIndex = 0;
            apps.refresh();
            visible = true;
            search.forceActiveFocus();
        }
        shown = !shown;
    }

    function run(index: int): void {
        const source = filtered.mapToSource(filtered.index(index, 0));
        if (source.valid) {
            apps.all.trigger(source.row, "", null);
            shown = false;
        }
    }

    visible: false
    color: "transparent"
    flags: Qt.FramelessWindowHint

    LayerShell.Window.scope: "macdock-launchpad"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityExclusive

    Kicker.RootModel {
        id: apps

        property var all: null

        autoPopulate: false
        flat: true
        sorted: true
        showSeparators: false
        showAllApps: true
        showAllAppsCategorized: false
        showTopLevelItems: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        onRefreshed: all = modelForRow(0)
        Component.onCompleted: refresh()
    }

    KItemModels.KSortFilterProxyModel {
        id: filtered

        sourceModel: apps.all
        filterRoleName: "display"
        filterCaseSensitivity: Qt.CaseInsensitive
        filterString: search.text
    }

    Rectangle {
        id: content

        anchors.fill: parent
        color: Qt.rgba(0.08, 0.08, 0.1, 0.88)
        opacity: win.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
                onRunningChanged: {
                    if (!running && !win.shown)
                        win.visible = false;
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: win.shown = false
        }

        Item {
            anchors.fill: parent
            // Os apps "chegam" de perto, como no macOS.
            scale: win.shown ? 1 : 1.15

            Behavior on scale {
                NumberAnimation {
                    duration: 260
                    easing.type: Easing.OutCubic
                }
            }

            QQC2.TextField {
                id: search

                anchors.top: parent.top
                anchors.topMargin: 50
                anchors.horizontalCenter: parent.horizontalCenter
                width: 260
                placeholderText: "Buscar"
                horizontalAlignment: Text.AlignHCenter
                color: "white"
                placeholderTextColor: Qt.rgba(1, 1, 1, 0.5)
                font.family: "Inter"
                background: Rectangle {
                    radius: 8
                    color: Qt.rgba(1, 1, 1, 0.12)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.2)
                }
                onTextChanged: grid.currentIndex = 0
                Keys.onEscapePressed: win.shown = false
                Keys.onReturnPressed: win.run(grid.currentIndex)
                Keys.onEnterPressed: win.run(grid.currentIndex)
                Keys.onDownPressed: grid.moveCurrentIndexDown()
                Keys.onUpPressed: grid.moveCurrentIndexUp()
                Keys.onTabPressed: grid.moveCurrentIndexRight()
            }

            GridView {
                id: grid

                anchors.top: search.bottom
                anchors.topMargin: 40
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 40
                anchors.horizontalCenter: parent.horizontalCenter
                width: cellWidth * 7
                cellWidth: Math.min(200, Math.floor(content.width * 0.8 / 7))
                cellHeight: 160
                clip: true
                model: filtered

                delegate: Item {
                    id: app

                    required property int index
                    required property var model

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: 14
                        color: Qt.rgba(1, 1, 1, 0.1)
                        visible: app.GridView.isCurrentItem && search.text !== ""
                    }

                    Kirigami.Icon {
                        id: appIcon

                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 16
                        width: 88
                        height: 88
                        roundToIconSize: false
                        source: app.model.decoration
                        opacity: area.pressed ? 0.6 : 1
                    }

                    Text {
                        anchors.top: appIcon.bottom
                        anchors.topMargin: 8
                        width: parent.width - 16
                        x: 8
                        text: app.model.display ?? ""
                        color: "white"
                        font.family: "Inter"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }

                    MouseArea {
                        id: area

                        anchors.fill: parent
                        onClicked: win.run(app.index)
                    }
                }
            }
        }
    }
}
