import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.common

// Área de notificação (StatusNotifierItem).
Row {
    id: root
    required property var barWindow
    spacing: 3

    Repeater {
        model: SystemTray.items

        delegate: GlassButton {
            id: btn
            required property var modelData
            width: 24
            height: 30

            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !btn.modelData.onlyMenu) {
                    btn.modelData.activate();
                } else if (mouse.button === Qt.MiddleButton) {
                    btn.modelData.secondaryActivate();
                } else if (btn.modelData.hasMenu) {
                    const p = btn.mapToItem(null, 0, 0);
                    btn.modelData.display(root.barWindow, p.x, p.y);
                }
            }
            onWheel: wheel => btn.modelData.scroll(Math.sign(wheel.angleDelta.y), false)

            IconImage {
                anchors.centerIn: parent
                implicitSize: 18
                source: btn.modelData.icon
            }
        }
    }
}
