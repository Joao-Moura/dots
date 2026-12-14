import QtQuick
import Quickshell
import qs.common

// Hora em cima, data embaixo — clique abre o calendário.
GlassButton {
    id: root

    implicitWidth: Math.max(timeText.implicitWidth, dateText.implicitWidth) + 18

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        GlassText {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            font.pixelSize: Config.fontSize + 2
            text: Qt.formatDateTime(clock.date, "HH:mm")
        }
        GlassText {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            font.pixelSize: Config.fontSize + 2
            text: Qt.formatDateTime(clock.date, "dd/MM/yyyy")
        }
    }
}
