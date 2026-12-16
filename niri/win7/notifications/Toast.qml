import QtQuick
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.common

// Balão de notificação. Clique: ação padrão (ou dispensa).
LightPanel {
    id: root
    property var notification: null

    readonly property bool critical: !!notification && notification.urgency === NotificationUrgency.Critical
    readonly property var extraActions: {
        const out = [];
        const acts = notification ? notification.actions : [];
        for (let i = 0; i < acts.length; i++)
            if (acts[i].identifier !== "default")
                out.push(acts[i]);
        return out;
    }

    implicitHeight: Math.max(60, content.implicitHeight + 20)
    radius: 6
    border.color: critical ? "#c0504d" : Theme.lightBorder
    // Notificações mantêm o gradiente Aero claro (o painel branco é só p/ popups).
    gradient: Gradient {
        GradientStop { position: 0.0; color: Theme.lightTop }
        GradientStop { position: 1.0; color: Theme.lightBottom }
    }

    function defaultAction() {
        const acts = notification ? notification.actions : [];
        for (let i = 0; i < acts.length; i++)
            if (acts[i].identifier === "default")
                return acts[i];
        return null;
    }

    // Todo balão expira sozinho (inclusive os marcados como "críticos" —
    // ex.: notificações de screenshot). Hover pausa a contagem.
    Timer {
        running: !!root.notification && !hover.containsMouse
        interval: {
            const t = root.notification ? root.notification.expireTimeout : -1;
            if (t > 0)
                return Math.min(t * 1000, 30000);   // honra o pedido do app, limitado a 30s
            // -1/0 (padrão/"nunca"): usa o tempo do shell; crítico dura o dobro.
            return root.critical ? Config.notificationTimeout * 2 : Config.notificationTimeout;
        }
        onTriggered: root.notification.expire()
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            const a = root.defaultAction();
            if (a)
                a.invoke();
            else
                root.notification.dismiss();
        }
    }

    Item {
        id: iconBox
        x: 10
        y: 10
        width: 32
        height: 32

        Image {
            id: img
            anchors.fill: parent
            source: Apps.safeImage(root.notification ? root.notification.image : "")
            sourceSize: Qt.size(64, 64)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            visible: status === Image.Ready
        }
        IconImage {
            anchors.fill: parent
            visible: !img.visible
            source: Apps.iconPath(root.notification ? root.notification.appIcon : "", "dialog-information")
        }
    }

    Column {
        id: content
        anchors.left: iconBox.right
        anchors.leftMargin: 10
        anchors.right: closeBtn.left
        anchors.rightMargin: 6
        anchors.top: parent.top
        anchors.topMargin: 10
        spacing: 3

        WText {
            width: parent.width
            text: Apps.stripMarkup(root.notification ? root.notification.summary : "")
            color: Theme.headerText
            font.bold: true
            font.pixelSize: Config.fontTitle
            elide: Text.ElideRight
        }
        WText {
            width: parent.width
            visible: text !== ""
            text: Apps.stripMarkup(root.notification ? root.notification.body : "")
            font.pixelSize: Config.fontTitle
            wrapMode: Text.Wrap
            maximumLineCount: 5
            elide: Text.ElideRight
        }
        Row {
            visible: root.extraActions.length > 0
            spacing: 14
            topPadding: 2

            Repeater {
                model: root.extraActions
                WText {
                    required property var modelData
                    text: modelData.text
                    color: Theme.link
                    font.underline: actArea.containsMouse
                    MouseArea {
                        id: actArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
        WText {
            visible: text !== ""
            text: Apps.stripMarkup(root.notification ? root.notification.appName : "")
            color: Theme.textDim
            font.pixelSize: Config.fontCaption
        }
    }

    MouseArea {
        id: closeBtn
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 6
        width: 20
        height: 18
        hoverEnabled: true
        onClicked: root.notification.dismiss()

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
