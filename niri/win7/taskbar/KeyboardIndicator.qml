import QtQuick
import qs.common
import qs.services

// Indicador/alternador de IME. Estado vem do singleton Keyboard (compartilhado
// com o atalho Mod+Alt+J via IPC). "US" = normal (XKB us-intl), "JP" = mozc.
GlassButton {
    id: root

    implicitWidth: 28
    active: Keyboard.japanese   // acende o botão quando o japonês está ligado

    onClicked: Keyboard.toggle()

    GlassText {
        anchors.centerIn: parent
        text: Keyboard.japanese ? "JP" : "US"
        font.pixelSize: Config.fontCaption
        font.bold: true
    }
}
