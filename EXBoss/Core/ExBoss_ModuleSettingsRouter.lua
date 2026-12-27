


local ExwindTools = _G.ExwindTools
local EXUI = ExwindTools and ExwindTools.UI
if not EXUI then return end



local ROUTABLE_SETTINGS_PAGES = {
    timerbar = true,
    bunbar = true,
    countdown = true,
    flashtextmedium = true,
    ringprogress = true,
    iconalert = true,
    castprogressbar = true,
    extrashieldbar = true,
    dungeonextras = true,
    mythiccast = true,
    interrupttracker = true,
}


EXUI:RegisterModuleSettingsRouter("EXBoss", function(settingsPage)
    if ROUTABLE_SETTINGS_PAGES[settingsPage] ~= true then
        error("EXBoss settings router received undeclared page: " .. tostring(settingsPage), 2)
    end

    local panel = ExBoss and ExBoss.UI and ExBoss.UI.Panel
    if not panel or type(panel.Show) ~= "function" or type(panel.SetTab) ~= "function" then
        error("EXBoss settings panel is unavailable", 2)
    end
    panel:Show()
    panel:SetTab(settingsPage)
end)
