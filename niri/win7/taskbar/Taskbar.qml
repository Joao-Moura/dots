import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.popups

// Uma barra por monitor (instanciada via Variants em shell.qml).
Scope {
    id: scope
    required property var modelData
    property bool startMenuOpen: false
    signal startRequested(var screen)

    PanelWindow {
        id: bar
        screen: scope.modelData
        anchors {
            left: true
            right: true
            bottom: true
        }
        implicitHeight: Config.barHeightScaled
        color: "transparent"
        WlrLayershell.namespace: "win7-taskbar"
        WlrLayershell.layer: WlrLayer.Top

        // Conteúdo montado em "espaço de projeto" (altura base, largura
        // = largura real / escala) e ampliado por transform. Assim a
        // barra preenche toda a tela, mas fontes/ícones/botões crescem
        // junto com Config.scale.
        Item {
            id: content
            width: Config.scale > 0 ? bar.width / Config.scale : bar.width
            height: Config.barHeight
            transform: Scale {
                origin.x: 0
                origin.y: 0
                xScale: Config.scale
                yScale: Config.scale
            }

            Glass {
                anchors.fill: parent
                glossy: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.topMargin: 2
                anchors.bottomMargin: 1
                spacing: 2

                StartOrb {
                    Layout.fillHeight: true
                    open: scope.startMenuOpen
                    onClicked: scope.startRequested(bar.screen)
                }

                TaskList {
                    screen: bar.screen
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    onGroupMenuRequested: (group, button, contextMenu) => jumpList.openFor(group, button, contextMenu)
                }

                Tray {
                    barWindow: bar
                    Layout.alignment: Qt.AlignVCenter
                    Layout.rightMargin: 2
                }

                // Indicador us/jp desativado: o fcitx5 já exibe o próprio ícone
                // na bandeja. Para reativar, descomente este bloco — o componente
                // KeyboardIndicator.qml e o serviço Keyboard.qml continuam no repo.
                // KeyboardIndicator {
                //     Layout.fillHeight: true
                // }

                MediaIndicator {
                    id: mediaButton
                    Layout.fillHeight: true
                    onPopupRequested: mediaPopup.openAt(mediaButton)
                }

                VolumeIndicator {
                    id: volumeButton
                    Layout.fillHeight: true
                    onPopupRequested: volumePopup.openAt(volumeButton)
                }

                BatteryIndicator {
                    Layout.fillHeight: true
                }

                ClockButton {
                    id: clockButton
                    Layout.fillHeight: true
                    onClicked: calendar.openAt(clockButton)
                }

                ShowDesktopButton {
                    Layout.fillHeight: true
                }
            }
        }
    }

    JumpList {
        id: jumpList
        screen: bar.screen
    }

    MediaPopup {
        id: mediaPopup
        screen: bar.screen
    }

    VolumePopup {
        id: volumePopup
        screen: bar.screen
    }

    CalendarPopup {
        id: calendar
        screen: bar.screen
    }
}
