local ExBoss = _G.ExBoss
local ET = _G.ExwindTools
if not ExBoss or not ET or not ET.UnifiedPanel then return end

local Shell = ET.UnifiedPanel
local BossPanel = ExBoss.UI and ExBoss.UI.Panel
if not BossPanel then return end



local Provider = { id = "boss", hasTopTabs = true, navRatio = 0.22 }

function Provider:GetLayoutMode(route)

    local tab = type(route) == "table" and route.tab or BossPanel:GetCurrentTab()
    local splitRoutes = {
        boss = true, trash = true, globalsettings = true, tools = true,
        timerbar = true, bunbar = true, countdown = true, flashtextmedium = true,
        ringprogress = true, iconalert = true,
        castprogressbar = true, extrashieldbar = true, dungeonextras = true,
        mythiccast = true,
        interrupttracker = true,
    }
    return splitRoutes[tab] and "tabs_split" or "tabs_full"
end

function Provider:Mount(hosts, metrics)
    self.Hosts = hosts
    BossPanel:MountUnified(hosts, Shell)
end

function Provider:Relayout(metrics)
    BossPanel:RelayoutUnified()
end

function Provider:ApplyRoute(route)

    local wasShown = BossPanel._frame and BossPanel._frame:IsShown()
    if type(route) == "table" and route.tab and BossPanel:GetCurrentTab() ~= route.tab then
        BossPanel:SetTab(route.tab)
    end
    BossPanel:RefreshUnifiedTabs()
    BossPanel._frame:Show()


    if not wasShown then
        BossPanel:SetTab(BossPanel:GetCurrentTab())
    end


    if C_Timer and C_Timer.After then
        C_Timer.After(0.05, function()


            if Shell.Frame and Shell.Frame:IsShown() and Shell.ActiveProvider == "boss"
                and ExBoss.HandleChangelogPopupOnUIOpen then
                ExBoss:HandleChangelogPopupOnUIOpen()
            end
        end)
    end
end

function Provider:Hide()
    BossPanel:Hide()
end

Shell:RegisterProvider("boss", Provider)
