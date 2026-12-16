import QtQuick
import Quickshell.Widgets
import qs.common

// Linha de app no painel branco do menu Iniciar.
MouseArea {
    id: root
    property var entry: null
    property int iconSize: 32
    property bool highlighted: false
    property string subtitle: ""
    signal activated()

    height: iconSize + (iconSize >= 32 ? 10 : 8)
    hoverEnabled: true
    onClicked: root.activated()

    SelectionHighlight {
        anchors.fill: parent
        anchors.margins: 1
        active: root.highlighted
    }

    IconImage {
        id: icon
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: root.iconSize
        source: Apps.iconForEntry(root.entry)
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        WText {
            width: parent.width
            text: root.entry ? (root.entry.name || "") : ""
            font.pixelSize: Config.fontLabel
            elide: Text.ElideRight
        }
        WText {
            width: parent.width
            visible: text !== ""
            text: root.subtitle
            color: Theme.textDim
            font.pixelSize: Config.fontSmall
            elide: Text.ElideRight
        }
    }
}
