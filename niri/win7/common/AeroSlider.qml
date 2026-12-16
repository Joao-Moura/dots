import QtQuick

// Slider "Aero" do Win7 (trilho + preenchimento + handle), horizontal ou
// vertical. `value` em 0..1; emite `moved(v)` ao arrastar, clicar ou rolar.
//
//   AeroSlider {                      // barra de tempo (horizontal)
//       width: 120; height: 14
//       value: frac; hitMargin: 4
//       onMoved: v => seek(v)
//   }
//   AeroSlider {                      // mixer (vertical, com marcações)
//       width: 44; height: 120
//       vertical: true; ticks: true; wheelStep: 0.05
//       value: vol; fillColor: muted ? Theme.sliderFillMuted : Theme.sliderFill
//       onMoved: v => setVolume(v)
//   }
Item {
    id: root

    property bool vertical: false
    property real value: 0
    property bool ticks: false                 // marcações laterais (mixer)
    property bool handleVisible: true
    property color fillColor: Theme.sliderFill
    property real wheelStep: 0                  // 0 = sem rolagem
    property int hitMargin: 0                   // amplia a área de clique (eixo perpendicular)
    signal moved(real v)

    readonly property real v: Math.max(0, Math.min(1, value))

    readonly property real len: vertical ? height : width   // comprimento no eixo
    readonly property int handleAlong: vertical ? 11 : 9     // ao longo do eixo
    readonly property int handleAcross: vertical ? 22 : 13   // perpendicular

    // ── Marcações (11 traços de cada lado) — só no mixer ──
    Repeater {
        model: root.ticks ? 11 : 0
        Rectangle {
            required property int index
            x: 3
            y: index * (root.height - 1) / 10
            width: 6; height: 1
            color: Theme.sliderTick
        }
    }
    Repeater {
        model: root.ticks ? 11 : 0
        Rectangle {
            required property int index
            x: root.width - 9
            y: index * (root.height - 1) / 10
            width: 6; height: 1
            color: Theme.sliderTick
        }
    }

    // ── Trilho ──
    Rectangle {
        id: track
        anchors.centerIn: parent
        width: root.vertical ? 5 : root.len
        height: root.vertical ? root.len : 5
        radius: 2
        color: Theme.sliderTrack
        border.color: Theme.sliderTrackBorder
    }

    // ── Preenchimento (do início ao valor) ──
    Rectangle {
        anchors.horizontalCenter: root.vertical ? track.horizontalCenter : undefined
        anchors.bottom: root.vertical ? track.bottom : undefined
        anchors.verticalCenter: root.vertical ? undefined : track.verticalCenter
        anchors.left: root.vertical ? undefined : track.left
        width: root.vertical ? 5 : track.width * root.v
        height: root.vertical ? track.height * root.v : 5
        radius: 2
        color: root.fillColor
    }

    // ── Handle ──
    Rectangle {
        id: handle
        visible: root.handleVisible
        width: root.vertical ? root.handleAcross : root.handleAlong
        height: root.vertical ? root.handleAlong : root.handleAcross
        radius: 2
        x: root.vertical ? (root.width - width) / 2
                         : Math.max(0, Math.min(root.len - width, root.v * root.len - width / 2))
        y: root.vertical ? (1 - root.v) * (root.len - height)
                         : (root.height - height) / 2
        border.color: Theme.sliderHandleBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.sliderHandleTop }
            GradientStop { position: 1.0; color: Theme.sliderHandleBottom }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.topMargin: root.vertical ? 0 : -root.hitMargin
        anchors.bottomMargin: root.vertical ? 0 : -root.hitMargin
        enabled: root.enabled
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        function emitFrom(x, y) {
            const f = root.vertical ? 1 - y / height : x / width;
            root.moved(Math.max(0, Math.min(1, f)));
        }
        onPressed: mouse => emitFrom(mouse.x, mouse.y)
        onPositionChanged: mouse => { if (pressed) emitFrom(mouse.x, mouse.y); }
        onWheel: wheel => {
            if (root.wheelStep !== 0)
                root.moved(Math.max(0, Math.min(1, root.v + wheel.angleDelta.y / 120 * root.wheelStep)));
        }
    }
}
