import QtQuick

// Superfície de vidro Aero. glossy = divisão brilhante no meio (barra de tarefas).
Rectangle {
    id: root
    property bool glossy: true

    property Gradient glossyGradient: Gradient {
        GradientStop { position: 0.0; color: Theme.glassTop }
        GradientStop { position: 0.49; color: Theme.glassMidHi }
        GradientStop { position: 0.51; color: Theme.glassMidLo }
        GradientStop { position: 1.0; color: Theme.glassBottom }
    }
    property Gradient smoothGradient: Gradient {
        GradientStop { position: 0.0; color: Theme.glassMidHi }
        GradientStop { position: 0.10; color: Theme.glassMidLo }
        GradientStop { position: 1.0; color: Theme.glassBottom }
    }

    gradient: glossy ? glossyGradient : smoothGradient
    border.width: 1
    border.color: Theme.glassOuterBorder

    // Fio de luz interno
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, root.radius - 1)
        color: "transparent"
        border.width: 1
        border.color: Theme.glassInnerBorder
    }
}
