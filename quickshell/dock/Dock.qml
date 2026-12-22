pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: root

    required property ShellScreen modelData

    readonly property int iconSize: 48
    readonly property real maxScale: 1.7
    readonly property int reach: 150     // distância, em px, que a ampliação alcança
    readonly property int pad: 8
    readonly property int gap: 8
    readonly property int frame: 10      // moldura do Caelestia (border.thickness)
    readonly property int lift: 8        // espaço entre a moldura e o dock
    readonly property int panelHeight: iconSize + pad * 2 + 4

    // Reserva o espaço em janela à parte, para a posição não depender da
    // ordem em que o dock e o Caelestia abrem.
    PanelWindow {
        screen: root.modelData
        WlrLayershell.namespace: "dock-exclusion"
        anchors.bottom: true
        implicitWidth: 1
        implicitHeight: 1
        exclusiveZone: root.panelHeight + root.lift
        color: "transparent"
        mask: Region {}
    }

    PanelWindow {
        id: win

        screen: root.modelData
        WlrLayershell.namespace: "dock"
        WlrLayershell.layer: WlrLayer.Top
        exclusionMode: ExclusionMode.Ignore
        anchors.bottom: true
        margins.bottom: root.frame + root.lift
        implicitWidth: Math.min(root.modelData.width - 120, row.restWidth + 260)
        implicitHeight: root.panelHeight + root.iconSize * (root.maxScale - 1) + 50
        color: "transparent"
        // Só o dock recebe o mouse; o resto da janela deixa o clique passar.
        mask: Region {
            item: hoverArea
        }

        Rectangle {
            id: panel

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: row.width + root.pad * 2
            height: root.panelHeight
            radius: 20
            color: Qt.alpha(Theme.surface, 0.55)
            border.width: 1
            border.color: Qt.alpha(Theme.text, 0.18)
        }

        Item {
            id: hoverArea

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: panel.width
            // Com o mouse em cima, inclui a parte dos ícones que passa do painel.
            height: root.panelHeight + (hover.hovered ? root.iconSize * (root.maxScale - 1) : 0)

            HoverHandler {
                id: hover
            }

            Row {
                id: row

                // Força da ampliação: 0 em repouso, 1 com o mouse no dock.
                property real strength: hover.hovered ? 1 : 0
                readonly property real restWidth: {
                    let w = -root.gap;
                    for (const id of Apps.items)
                        w += restSize(id) + root.gap;
                    return w;
                }
                // Quanto a fileira cresce com o mouse no meio dela.
                readonly property real growth: root.iconSize * (root.maxScale - 1) * root.reach / (root.iconSize + root.gap)
                // Posição do mouse medida no dock em repouso. Só usa valores
                // fixos: depender da largura animada criaria um ciclo.
                property real mouse: 0

                function restSize(id: string): real {
                    return id === ":separator" ? 1 : root.iconSize;
                }

                function restCenter(index: int): real {
                    let x = 0;
                    for (let i = 0; i < index; i++)
                        x += restSize(Apps.items[i]) + root.gap;
                    return x + restSize(Apps.items[index] ?? "") / 2;
                }

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.pad + 4
                spacing: root.gap

                Binding on mouse {
                    when: hover.hovered
                    value: row.restWidth / 2 + (hover.point.scenePosition.x - win.width / 2) * row.restWidth / (row.restWidth + row.growth)
                    restoreMode: Binding.RestoreNone
                }

                Behavior on strength {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                Repeater {
                    model: ScriptModel {
                        values: [...Apps.items]
                    }

                    DockItem {
                        required property int index

                        iconSize: root.iconSize
                        maxScale: root.maxScale
                        zoom: {
                            const d = Math.abs(row.mouse - row.restCenter(index));
                            const near = d < root.reach ? (1 + Math.cos(Math.PI * d / root.reach)) / 2 : 0;
                            return 1 + (root.maxScale - 1) * near * row.strength;
                        }
                    }
                }
            }
        }
    }
}
