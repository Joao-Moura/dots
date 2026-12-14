import QtQuick

// "X" desenhado (não depende de fonte com o caractere ✕).
Item {
    id: root
    property color color: Theme.textDim
    implicitWidth: 9
    implicitHeight: 9

    Repeater {
        model: [45, -45]
        Rectangle {
            required property int modelData
            anchors.centerIn: parent
            width: Math.hypot(root.width, root.height)
            height: 1.6
            radius: 1
            rotation: modelData
            color: root.color
            antialiasing: true
        }
    }
}
