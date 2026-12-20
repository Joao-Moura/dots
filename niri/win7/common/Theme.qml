pragma Singleton
import QtQuick
import Quickshell

// Paleta "Aero" (vidro azul do Windows 7).
Singleton {
    readonly property string font: Config.fontFamily

    // Controles do mini-player (estilo WMP): cinza de fundo/anel dos botões
    // e a borda dos botões laterais.
    readonly property color mediaTrayBg: "#404143"
    readonly property color mediaCtrlBorder: "#6c6d71"

    // Vidro
    readonly property color glassTop: Qt.rgba(0.60, 0.74, 0.88, 0.55)
    readonly property color glassMidHi: Qt.rgba(0.30, 0.44, 0.60, 0.62)
    readonly property color glassMidLo: Qt.rgba(0.13, 0.22, 0.35, 0.74)
    readonly property color glassBottom: Qt.rgba(0.09, 0.16, 0.27, 0.82)
    readonly property color glassOuterBorder: Qt.rgba(0, 0, 0, 0.55)
    readonly property color glassInnerBorder: Qt.rgba(1, 1, 1, 0.30)
    readonly property color textOnGlass: "#ffffff"
    readonly property color textShadow: Qt.rgba(0, 0, 0, 0.65)

    // Superfície clara padrão dos popups (música, mixer, calendário, menus) =
    // a "parte branca" do menu Iniciar. Centraliza para padronizar o visual.
    readonly property color menuBg: "#ffffff"
    readonly property color menuBorder: Qt.rgba(0, 0, 0, 0.45)

    // Painéis claros — gradiente Aero (hoje só nas notificações/Toast)
    readonly property color lightTop: "#fdfeff"
    readonly property color lightBottom: "#e3ebf6"
    readonly property color lightBorder: "#8696ae"
    readonly property color separator: "#cdd6e3"

    readonly property color text: "#1e1e1e"
    readonly property color textDim: "#6d6d6d"
    readonly property color headerText: "#1e3287"
    readonly property color link: "#1a5aa6"

    // Seleção (azul claro do Explorer)
    readonly property color selTop: "#eaf3fd"
    readonly property color selBottom: "#cbe2f9"
    readonly property color selBorder: "#7da2ce"

    // Acentos
    readonly property color focusBorder: "#3d7bad"   // foco de campo / "hoje" no calendário
    readonly property color closeHover: "#c7504d"    // fundo do "x" ao passar o mouse
    readonly property color groupBoxLine: "#a9b4c4"  // borda das molduras do mixer

    // Slider "Aero" (volume, barra de tempo)
    readonly property color sliderTrack: "#d5dce6"
    readonly property color sliderTrackBorder: "#8796ad"
    readonly property color sliderFill: "#3c7fd1"
    readonly property color sliderFillMuted: "#9aa5b5"
    readonly property color sliderTick: "#9aa7bb"
    readonly property color sliderHandleTop: "#ffffff"
    readonly property color sliderHandleBottom: "#cfdcec"
    readonly property color sliderHandleBorder: "#6f86a6"
}
