import QtQuick
import Quickshell.Services.UPower
import qs.common

// Bateria desenhada (não depende do tema de ícones). Some em desktops.
Item {
    id: root
    readonly property var dev: UPower.displayDevice
    readonly property bool present: !!(dev && dev.isLaptopBattery)
    readonly property real percent: !present ? 0 : (dev.percentage > 1 ? dev.percentage : dev.percentage * 100)
    readonly property bool charging: present && (dev.state === UPowerDeviceState.Charging
                                                 || dev.state === UPowerDeviceState.FullyCharged)

    visible: present
    implicitWidth: present ? 34 : 0

    Rectangle {
        id: body
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -1
        width: 22
        height: 12
        radius: 2
        color: Qt.rgba(0, 0, 0, 0.25)
        border.width: 1
        border.color: "white"

        Rectangle {
            x: 2
            y: 2
            height: parent.height - 4
            width: (parent.width - 4) * Math.max(0, Math.min(1, root.percent / 100))
            radius: 1
            color: root.percent > 30 ? "#5fd35f" : (root.percent > 12 ? "#f0c43c" : "#e04848")
        }
    }

    Rectangle {
        anchors.left: body.right
        anchors.verticalCenter: body.verticalCenter
        width: 2
        height: 6
        color: "white"
    }

    GlassText {
        visible: root.charging
        anchors.centerIn: body
        text: "⚡"
        font.pixelSize: Config.fontCaption
    }
}
