import QtQuick
import Quickshell.Widgets

// Linha de menu clara com realce azul ao passar o mouse.
MouseArea {
    id: root
    property string text: ""
    property string iconSource: ""
    property bool bold: false
    property bool closable: false
    property int inset: 0              // recuo extra do texto (ex.: gutter do menu)
    property real hoverTintAlpha: 1.0  // <1 deixa o fundo do realce translúcido (ex.: gutter)
    signal triggered()
    signal closeRequested()

    implicitHeight: 28
    hoverEnabled: true
    onClicked: root.triggered()

    SelectionHighlight {
        anchors.fill: parent
        active: root.containsMouse
        tintAlpha: root.hoverTintAlpha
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
        anchors.leftMargin: (icon.visible ? 8 : 10) + root.inset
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
            color: closeBtn.containsMouse ? Theme.closeHover : "transparent"
        }
        CloseGlyph {
            anchors.centerIn: parent
            color: closeBtn.containsMouse ? "white" : Theme.textDim
        }
    }
}
