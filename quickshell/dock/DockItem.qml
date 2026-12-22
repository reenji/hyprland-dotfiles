import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property string modelData
    required property int iconSize
    required property real maxScale
    required property real zoom

    readonly property bool isMenu: modelData === ":menu"
    readonly property bool isSeparator: modelData === ":separator"
    readonly property DesktopEntry entry: isMenu || isSeparator ? null : Apps.entryFor(modelData)
    readonly property var windows: Apps.windows[modelData] ?? []

    function trigger(newWindow: bool): void {
        if (isMenu) {
            Quickshell.execDetached(["caelestia", "shell", "drawers", "toggle", "launcher"]);
            return;
        }
        if (newWindow || windows.length === 0)
            bounce.restart();
        if (newWindow)
            Apps.launch(modelData);
        else
            Apps.activate(modelData);
    }

    width: isSeparator ? 1 : iconSize * zoom
    // Altura fixa: se variasse, a fileira recalcularia o layout em ciclo.
    height: iconSize * maxScale

    Rectangle {
        visible: root.isSeparator
        anchors.bottom: parent.bottom
        width: 1
        height: root.iconSize
        color: Qt.alpha(Theme.text, 0.3)
    }

    // Desenhado no tamanho máximo e reduzido, para não borrar ao ampliar.
    Item {
        id: icon

        property real jump: 0

        visible: !root.isSeparator
        width: root.iconSize * root.maxScale
        height: width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: jump
        transformOrigin: Item.Bottom
        scale: root.zoom / root.maxScale

        IconImage {
            anchors.fill: parent
            visible: !root.isMenu
            mipmap: true
            source: root.isMenu || root.isSeparator ? "" : Quickshell.iconPath(root.entry?.icon || root.modelData, "application-x-executable")
        }

        Rectangle {
            visible: root.isMenu
            anchors.fill: parent
            anchors.margins: parent.width * 0.06
            radius: width * 0.24
            color: Qt.alpha(Theme.text, 0.16)

            Grid {
                anchors.centerIn: parent
                columns: 3
                spacing: icon.width * 0.07

                Repeater {
                    model: 9

                    Rectangle {
                        width: icon.width * 0.14
                        height: width
                        radius: width * 0.3
                        color: Theme.text
                    }
                }
            }
        }
    }

    // App aberto
    Rectangle {
        visible: root.windows.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
        width: 4
        height: 4
        radius: 2
        color: Theme.text
    }

    // Nome do app
    Rectangle {
        visible: opacity > 0
        opacity: mouse.containsMouse ? 1 : 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.iconSize * root.zoom + 10
        width: label.width + 20
        height: label.height + 10
        radius: 8
        color: Qt.alpha(Theme.surface, 0.9)

        Text {
            id: label

            anchors.centerIn: parent
            text: root.isMenu ? "Apps" : root.entry?.name ?? root.modelData
            color: Theme.text
            font.family: "Rubik"
            font.pixelSize: 13
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -12
        height: root.iconSize * root.zoom + 12
        enabled: !root.isSeparator
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => root.trigger(event.button === Qt.MiddleButton)
    }

    SequentialAnimation {
        id: bounce

        loops: 2

        NumberAnimation {
            target: icon
            property: "jump"
            to: 18
            duration: 200
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: icon
            property: "jump"
            to: 0
            duration: 200
            easing.type: Easing.InQuad
        }
    }
}
