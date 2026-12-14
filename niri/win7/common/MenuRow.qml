import QtQuick
import Quickshell.Widgets

// Linha de menu clara com realce azul ao passar o mouse.
MouseArea {
    id: root
    property string text: ""
    property string iconSource: ""
    property bool bold: false
    property bool closable: false
    signal triggered()
    signal closeRequested()

    implicitHeight: 28
    hoverEnabled: true
    onClicked: root.triggered()

    Rectangle {
        anchors.fill: parent
        radius: 3
        visible: root.containsMouse
        border.width: 1
        border.color: Theme.selBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.selTop }
            GradientStop { position: 1.0; color: Theme.selBottom }
        }
    }

    IconImage {
        id: icon
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 16
        source: root.iconSource
        visible: root.iconSource !== ""
    }

    WText {
        anchors.left: icon.visible ? icon.right : parent.left
        anchors.leftMargin: icon.visible ? 8 : 10
        anchors.right: closeBtn.visible ? closeBtn.left : parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        elide: Text.ElideRight
        font.bold: root.bold
    }

    MouseArea {
        id: closeBtn
        visible: root.closable
        width: 20
        height: 20
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        hoverEnabled: true
        onClicked: root.closeRequested()

        Rectangle {
            anchors.fill: parent
            radius: 3
            color: closeBtn.containsMouse ? "#c7504d" : "transparent"
        }
        CloseGlyph {
            anchors.centerIn: parent
            color: closeBtn.containsMouse ? "white" : Theme.textDim
        }
    }
}
