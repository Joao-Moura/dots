import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.common
import qs.services

// Servidor de notificações (substitui o do DMS) + balões no canto.
Scope {
    id: root

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        // Corpo tratado como texto puro: sem HTML, links ou imagens remotas.
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: false
        onNotification: n => n.tracked = true
    }

    PanelWindow {
        // Segue o monitor focado (binding reativo), em vez de ficar
        // preso ao monitor padrão.
        screen: Niri.focusedScreenObj
        visible: server.trackedNotifications.values.length > 0
        anchors {
            bottom: true
            right: true
        }
        margins {
            bottom: 8
            right: 8
        }
        exclusiveZone: 0
        color: "transparent"
        implicitWidth: Math.round(340 * Config.scale)
        implicitHeight: Math.round(Math.max(1, col.implicitHeight) * Config.scale)
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "win7-notifications"

        // Conteúdo desenhado em escala "base" e ampliado por transform,
        // para acompanhar Config.scale sem reescrever cada dimensão.
        Item {
            width: 340
            height: Math.max(1, col.implicitHeight)
            transform: Scale {
                origin.x: 0
                origin.y: 0
                xScale: Config.scale
                yScale: Config.scale
            }

            Column {
                id: col
                width: parent.width
                spacing: 8

                Repeater {
                    model: server.trackedNotifications
                    delegate: Toast {
                        required property var modelData
                        notification: modelData
                        width: col.width
                    }
                }
            }
        }
    }
}
