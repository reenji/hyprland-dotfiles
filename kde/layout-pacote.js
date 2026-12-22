// Barra e dock do pacote plasma6-macos, com os apps deste PC.
for (const panel of panels())
    panel.remove();

function add(panel, type, groups = {}) {
    const widget = panel.addWidget(type);
    for (const group in groups) {
        widget.currentConfigGroup = [group];
        for (const key in groups[group])
            widget.writeConfig(key, groups[group][key]);
    }
    return widget;
}
const gap = { General: { expanding: false, length: 10 } };

// --- Barra do topo ---
const bar = new Panel;
bar.location = "top";
bar.height = 34;
bar.floating = false;
bar.lengthMode = "fill";
bar.hiding = "none";

add(bar, "org.kde.plasma.panelspacer", gap);
// Menu da maçã
const prompt = "qdbus6 org.kde.LogoutPrompt /LogoutPrompt ";
add(bar, "org.51n7.kMenu", { Apperance: {
    labelList: ["Sobre este computador", "Ajustes do sistema...", "Loja de apps...", "Forçar encerrar...", "Repouso", "Reiniciar...", "Desligar...", "Bloquear tela", "Sair"],
    iconList: ["help-hint", "settings-configure", "update-none", "error", "system-suspend", "system-reboot", "system-shutdown", "system-lock-screen", "system-log-out"],
    cmdList: ["kinfocenter", "systemsettings", "plasma-discover", "qdbus6 org.kde.KWin /KWin killWindow", "systemctl suspend", prompt + "promptReboot", prompt + "promptShutDown", "loginctl lock-session", prompt + "promptLogout"],
    separatorList: Array(9).fill("false"),
    width: 200,
} });
add(bar, "com.github.antroids.application-title-bar", { Appearance: {
    widgetButtonsAuroraeTheme: "MacSequoia-Light",
    widgetButtonsIconsTheme: "Aurorae",
    widgetButtonsMargins: 8,
    widgetElements: ["spacer", "windowCloseButton", "windowMinimizeButton", "windowMaximizeButton", "spacer"],
    widgetElementsDisabledMode: "Hide",
    widgetSpacing: 8,
    widgetToolTipMode: "Disabled",
    windowTitleFontSize: 10,
    windowTitleHideEmpty: true,
} });
add(bar, "org.kde.windowtitle", {
    Appearance: { altTxt: "Finder", firstSpace: 6, isBold: true, isCaps: true, txt: "<b>%w</b>", visible: false },
    Behavior: { showTooltip: false },
});
add(bar, "org.kde.plasma.appmenu");
add(bar, "org.kde.plasma.panelspacer");
add(bar, "org.kde.plasma.systemtray");
add(bar, "org.kde.plasma.panelspacer", gap);
add(bar, "KdeControlStation", { Appearance: {
    animations: true,
    customButtonImage: "step_object_Controller-symbolic",
    useCustomButtonImage: true,
    darkTheme: "MacSequoiaDark",
    lightTheme: "MacSequoiaLight",
    layout: 3,
    scale: 95,
    showPercentage: true,
    showScreenshot: true,
    transparency: true,
    transparencyLevel: 50,
} });
add(bar, "org.kde.plasma.digitalclock", { Appearance: {
    fontFamily: "SF Pro Display", fontWeight: 400, showDate: false, firstDayOfWeek: 0,
} });
add(bar, "org.kde.plasma.panelspacer", gap);

// --- Dock: 64 no pacote; aqui um pouco menor ---
const dock = new Panel;
dock.location = "bottom";
dock.height = 52;
dock.floating = true;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";
add(dock, "TahoeLauncher", { General: {
    customButtonImage: "view-app-grid", useCustomButtonImage: true,
    compactListItems: true, floating: true, numberColumns: 6, useSystemFontSettings: true,
} });
add(dock, "org.kde.plasma.icontasks", { General: {
    launchers: ["org.kde.dolphin", "firefox", "kitty", "discord", "spotify-launcher", "systemsettings"].map(id => `applications:${id}.desktop`),
} });
