import QtQuick
import Quickshell
import qs.common

// Calendário do relógio (semana começa no domingo, como no Win7 pt-BR).
PopupOverlay {
    id: root

    // Escala própria: um pouco maior que a global, para o calendário
    // (fonte inclusa) ficar mais legível. Ajuste o 1.12 a gosto.
    readonly property real calScale: Config.scale * 1.12

    popupWidth: Math.round(252 * calScale)
    popupHeight: Math.round(290 * calScale)

    property int viewYear: 2000
    property int viewMonth: 0
    readonly property int firstOffset: new Date(viewYear, viewMonth, 1).getDay()
    readonly property var dayNames: ["Do", "Se", "Te", "Qu", "Qu", "Se", "Sá"]

    function goToday() {
        const now = new Date();
        viewYear = now.getFullYear();
        viewMonth = now.getMonth();
    }

    function openAt(item) {
        goToday();
        openRightAlignedTo(item);
    }

    function shiftMonth(delta) {
        const d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    function capitalize(s) {
        return s.length ? s.charAt(0).toUpperCase() + s.slice(1) : s;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    LightPanel {
        x: root.panelX
        y: root.panelY
        width: 252
        height: 290
        scale: root.calScale
        transformOrigin: Item.TopLeft

        Column {
            x: 10
            y: 10
            width: parent.width - 20
            spacing: 6

            WText {
                width: parent.width
                text: root.capitalize(clock.date.toLocaleDateString(Qt.locale(Config.locale), "dddd, d 'de' MMMM 'de' yyyy"))
                color: Theme.link
                elide: Text.ElideRight
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToday()
                }
            }

            Separator {
                width: parent.width
            }

            // Navegação de mês
            Item {
                width: parent.width
                height: 24

                MouseArea {
                    id: prevBtn
                    width: 24
                    height: 24
                    hoverEnabled: true
                    onClicked: root.shiftMonth(-1)
                    WText { anchors.centerIn: parent; text: "◀"; font.pixelSize: Config.fontGlyph; color: prevBtn.containsMouse ? Theme.link : Theme.textDim }
                }
                WText {
                    anchors.centerIn: parent
                    text: root.capitalize(Qt.locale(Config.locale).standaloneMonthName(root.viewMonth, Locale.LongFormat)) + " de " + root.viewYear
                    color: Theme.headerText
                }
                MouseArea {
                    id: nextBtn
                    anchors.right: parent.right
                    width: 24
                    height: 24
                    hoverEnabled: true
                    onClicked: root.shiftMonth(1)
                    WText { anchors.centerIn: parent; text: "▶"; font.pixelSize: Config.fontGlyph; color: nextBtn.containsMouse ? Theme.link : Theme.textDim }
                }
            }

            Grid {
                columns: 7
                width: parent.width

                Repeater {
                    model: root.dayNames
                    WText {
                        required property string modelData
                        width: 232 / 7
                        height: 20
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.textDim
                    }
                }

                Repeater {
                    model: 42
                    Rectangle {
                        id: cell
                        required property int index
                        readonly property var day: new Date(root.viewYear, root.viewMonth, 1 - root.firstOffset + index)
                        readonly property bool inMonth: day.getMonth() === root.viewMonth
                        readonly property bool isToday: day.getFullYear() === clock.date.getFullYear()
                                                         && day.getMonth() === clock.date.getMonth()
                                                         && day.getDate() === clock.date.getDate()
                        width: 232 / 7
                        height: 26
                        radius: 2
                        color: "transparent"
                        border.width: isToday ? 1 : 0
                        border.color: Theme.focusBorder

                        // Mesmo realce Aero dos menus (borda + gradiente).
                        SelectionHighlight {
                            anchors.fill: parent
                            radius: 2
                            active: cellArea.containsMouse
                        }

                        WText {
                            anchors.centerIn: parent
                            text: cell.day.getDate()
                            color: cell.inMonth ? Theme.text : "#a0a8b4"
                            font.bold: cell.isToday
                        }
                        MouseArea {
                            id: cellArea
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }
        }
    }
}
