import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root

    required property int iconSize
    required property real maxZoom
    required property real zoom
    property alias source: icon.source
    property string label
    property bool open: false
    property bool bouncing: false
    property bool hovered: false
    property bool pressed: false

    signal clicked
    signal middleClicked
    signal menuRequested(anchor: Item)

    width: iconSize * zoom
    height: iconSize * maxZoom

    // Drawn at full size and scaled down, so magnifying does not blur it.
    Kirigami.Icon {
        id: icon

        property real jump: 0

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: jump
        width: root.iconSize * root.maxZoom
        height: width
        roundToIconSize: false
        animated: false
        smooth: true
        transformOrigin: Item.Bottom
        scale: root.zoom / root.maxZoom
        opacity: root.pressed ? 0.6 : 1
    }

    // App is open
    Rectangle {
        visible: root.open
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
        width: 4
        height: 4
        radius: 2
        color: Qt.alpha(Kirigami.Theme.textColor, 0.85)
    }

    // Name
    Rectangle {
        visible: root.hovered && root.zoom > 1.2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.iconSize * root.zoom + 8
        width: text.width + 20
        height: text.height + 8
        radius: 6
        color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.95)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

        Text {
            id: text

            anchors.centerIn: parent
            text: root.label
            color: Kirigami.Theme.textColor
            font.family: "Inter"
            font.pixelSize: 13
        }
    }

    // Bounces while the app opens. Finishes the cycle before stopping.
    SequentialAnimation {
        id: bounce

        NumberAnimation {
            target: icon
            property: "jump"
            to: root.iconSize * 0.6
            duration: 300
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: icon
            property: "jump"
            to: 0
            duration: 300
            easing.type: Easing.InQuad
        }
        onFinished: {
            if (root.bouncing)
                bounce.start();
        }
    }

    onBouncingChanged: {
        if (bouncing && !bounce.running)
            bounce.start();
    }
}
