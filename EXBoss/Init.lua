




local ExwindTools = _G.ExwindTools
if not ExwindTools then
    return
end

ExBoss._initLoaded = true

local function EnsureGeneralDB()
    EXBOSS12S2 = EXBOSS12S2 or {}
    EXBOSS12S2.ui = EXBOSS12S2.ui or {}
    EXBOSS12S2.ui.general = EXBOSS12S2.ui.general or {}
    local g = EXBOSS12S2.ui.general
    if g.bossAlertsEnabledMplus == nil then
        g.bossAlertsEnabledMplus = true
    else
        g.bossAlertsEnabledMplus = (g.bossAlertsEnabledMplus == true)
    end
    if g.bossAlertsEnabledRaid == nil then
        g.bossAlertsEnabledRaid = false
    else
        g.bossAlertsEnabledRaid = (g.bossAlertsEnabledRaid == true)
    end
    if g.disableEXBossInRaid == nil then
        g.disableEXBossInRaid = (g.bossAlertsEnabledRaid ~= true)
    else
        g.disableEXBossInRaid = (g.disableEXBossInRaid == true)
    end
    if g.hideTankBossAlertsForDps == nil then
        g.hideTankBossAlertsForDps = true
    else
        g.hideTankBossAlertsForDps = (g.hideTankBossAlertsForDps == true)
    end
    if g.hideTankBossAlertsForHeal == nil then
        g.hideTankBossAlertsForHeal = false
    else
        g.hideTankBossAlertsForHeal = (g.hideTankBossAlertsForHeal == true)
    end
    if g.encounterWarningsEnabled == nil then
        g.encounterWarningsEnabled = true
    else
        g.encounterWarningsEnabled = (g.encounterWarningsEnabled == true)
    end
    if g.encounterWarningSoundsEnabled == nil then
        g.encounterWarningSoundsEnabled = true
    else
        g.encounterWarningSoundsEnabled = (g.encounterWarningSoundsEnabled == true)
    end
    if g.disableBlizzardEncounterTimeline == nil then
        g.disableBlizzardEncounterTimeline = false
    else
        g.disableBlizzardEncounterTimeline = (g.disableBlizzardEncounterTimeline == true)
    end
    if g.enableBlizzardTimelineInRaid == nil then
        g.enableBlizzardTimelineInRaid = false
    else
        g.enableBlizzardTimelineInRaid = (g.enableBlizzardTimelineInRaid == true)
    end
    return g
end



local function IsCurrentBossSceneEnabled()
    local bossCfg = ExBoss and ExBoss.BossConfig
    if bossCfg and type(bossCfg.IsCurrentSceneEnabled) == "function" then
        local ok, enabled = pcall(bossCfg.IsCurrentSceneEnabled, bossCfg)
        if ok then
            return enabled ~= false
        end
    end

    local g = EnsureGeneralDB()
    local _, instanceType = GetInstanceInfo()
    if instanceType == "raid" then
        return g.disableEXBossInRaid ~= true
    end
    if instanceType == "party" then
        return g.bossAlertsEnabledMplus ~= false
    end
    return true
end

local function ReadGenericCVar(name)
    local key = tostring(name or "")
    if key == "" then return nil end
    local ok, value
    if C_CVar and C_CVar.GetCVar then
        ok, value = pcall(C_CVar.GetCVar, key)
    end
    if (not ok or value == nil) and type(GetCVar) == "function" then
        ok, value = pcall(GetCVar, key)
    end
    if not ok or value == nil then return nil end
    local s = tostring(value)
    if s == "" then return nil end
    return s
end

local function WriteGenericCVar(name, value)
    local key = tostring(name or "")
    local s = tostring(value or "")
    if key == "" or s == "" then return false end
    local ok = false
    if C_CVar and C_CVar.SetCVar then
        ok = pcall(C_CVar.SetCVar, key, s)
        if ok then return true end
    end
    if type(SetCVar) == "function" then
        ok = pcall(SetCVar, key, s)
        if ok then return true end
    end
    return false
end




local PROTECTED_ENCOUNTER_CVARS = {
    encounterWarningsEnabled = true,
    encounterTimelineEnabled = true,
    Sound_EnableEncounterWarningsSounds = true,
}

local function ApplySoundNumChannels128()
    local current = ReadGenericCVar("Sound_NumChannels")
    if current ~= "128" then
        WriteGenericCVar("Sound_NumChannels", "128")
    end
end

local function GetDesiredEncounterCVarValue(name)
    local key = tostring(name or "")
    local g = EnsureGeneralDB()
    if key == "encounterWarningsEnabled" then
        return (g.encounterWarningsEnabled ~= false) and "1" or "0"
    end
    if key == "encounterTimelineEnabled" then


        return ExBoss.DisplayPolicy.ShouldEnableBlizzardEncounterTimeline(g) and "1" or "0"
    end
    if key == "Sound_EnableEncounterWarningsSounds" then
        return (g.encounterWarningSoundsEnabled ~= false) and "1" or "2"
    end
    return nil
end

local function ApplyProtectedEncounterCVar(name)
    local key = tostring(name or "")
    if not PROTECTED_ENCOUNTER_CVARS[key] then
        return
    end
    local desired = GetDesiredEncounterCVarValue(key)
    if not desired then
        return
    end
    local current = ReadGenericCVar(key)
    if current ~= desired then
        WriteGenericCVar(key, desired)
    end
end

local function ScheduleProtectedEncounterCVarRepair(name)
    local key = tostring(name or "")
    if not PROTECTED_ENCOUNTER_CVARS[key] then
        return
    end
    C_Timer.After(0.1, function()
        ApplyProtectedEncounterCVar(key)
    end)
    C_Timer.After(0.5, function()
        ApplyProtectedEncounterCVar(key)
    end)
end

local function ScheduleAllProtectedEncounterCVarRepairs()
    ScheduleProtectedEncounterCVarRepair("encounterWarningsEnabled")
    ScheduleProtectedEncounterCVarRepair("encounterTimelineEnabled")
    ScheduleProtectedEncounterCVarRepair("Sound_EnableEncounterWarningsSounds")
end


ExwindTools:RegisterEvent("ADDON_LOADED", "ExBoss_Init_Loaded", function(event, addonName)
    local name = tostring(addonName or ""):lower()
    if name ~= "exboss" then return end

    if ExBoss.DB and ExBoss.DB.Init then
        ExBoss.DB:Init()
    end





    local ui = ExwindTools.UI
    if not ui or type(ui.AssertRegisteredDisplayModules) ~= "function" then
        error("EXBoss requires EXUI standard display contract auditor", 2)
    end
    ui:AssertRegisteredDisplayModules({
        "ExBoss.TimerBar",
        "ExBoss.IconAlert",
        "ExBoss.Countdown",
        "ExBoss.FlashTextMedium",
        "ExBoss.CastProgressBar",
        "ExBoss.ExtraShieldBar",
        "ExBoss.DungeonExtras",
        "ExBoss.RingProgress",
        "ExBoss.BunBar",
        "ExBoss.Tools.MythicCast",
        "ExBoss.Tools.InterruptTracker",
    }, {
        requirePage = true,
        requireSlider = true,
    })



    if type(EXBOSS12S2) == "table" and type(EXBOSS12S2.locale) == "table" then
        ExBoss:SetLocaleMode(EXBOSS12S2.locale.mode)
    end

    if ReadGenericCVar("encounterWarningsEnabled") == nil then
        WriteGenericCVar("encounterWarningsEnabled", "1")
    end
    if ReadGenericCVar("encounterTimelineEnabled") == nil then
        WriteGenericCVar("encounterTimelineEnabled", "1")
    end
    if ReadGenericCVar("Sound_EnableEncounterWarningsSounds") == nil then
        WriteGenericCVar("Sound_EnableEncounterWarningsSounds", "1")
    end
    ApplySoundNumChannels128()
    ScheduleAllProtectedEncounterCVarRepairs()
    C_Timer.After(0.1, ApplySoundNumChannels128)
    C_Timer.After(1.0, ApplySoundNumChannels128)

end)

ExwindTools:RegisterEvent("CVAR_UPDATE", "ExBoss_EncounterCVarGuard", function(event, cvarName)
    local key = tostring(cvarName or "")
    if PROTECTED_ENCOUNTER_CVARS[key] then
        ScheduleProtectedEncounterCVarRepair(key)
    end
end)

ExwindTools:RegisterEvent("PLAYER_ENTERING_WORLD", "ExBoss_EncounterCVarGuardPEW", function()
    ScheduleAllProtectedEncounterCVarRepairs()
    ApplySoundNumChannels128()
    C_Timer.After(0.5, ApplySoundNumChannels128)
end)





local DISPLAY_PREWARM_TASK = "ExBoss_DisplayRuntimePrewarm"
local DISPLAY_PREWARM_BUDGET_MS = 1
local displayPrewarm = {
    running = false,
    complete = false,
    held = {},
}

local function GetDisplayPrewarmOwners()
    local owners = {}
    local function Add(owner)
        if owner then owners[#owners + 1] = owner end
    end
    Add(ExBoss and ExBoss.UI and ExBoss.UI.TimerBar or nil)
    Add(ExBoss and ExBoss.UI and ExBoss.UI.BunBar or nil)
    Add(ExBoss and ExBoss.TrashCD and ExBoss.TrashCD.NameplateMarker or nil)
    return owners
end

local function BuildDisplayPrewarmJobs()
    local jobs = {}
    for _, owner in ipairs(GetDisplayPrewarmOwners()) do
        if owner and type(owner.GetPrewarmTargetCount) == "function"
            and type(owner.AcquirePrewarmObject) == "function"
            and type(owner.ReleasePrewarmObject) == "function" then
            local count = math.max(0, math.floor(tonumber(owner:GetPrewarmTargetCount()) or 0))
            for _ = 1, count do
                jobs[#jobs + 1] = owner
            end
        end
    end
    return jobs
end

local function ReleaseHeldDisplayPrewarmObjects()
    for index = #displayPrewarm.held, 1, -1 do
        local entry = displayPrewarm.held[index]
        displayPrewarm.held[index] = nil
        if entry and entry.owner and entry.object then
            entry.owner:ReleasePrewarmObject(entry.object)
        end
    end
end

local function CancelDisplayPrewarm()


    ReleaseHeldDisplayPrewarmObjects()
    ExwindTools.UI:StopFrameTask(DISPLAY_PREWARM_TASK)
    displayPrewarm.running = false
end

local function OnDisplayPrewarmError(message)
    ReleaseHeldDisplayPrewarmObjects()
    displayPrewarm.running = false
    geterrorhandler()(message)
end


local function StartDisplayPrewarm()
    if displayPrewarm.complete or displayPrewarm.running or InCombatLockdown() then
        return
    end
    local jobs = BuildDisplayPrewarmJobs()
    if #jobs == 0 then
        displayPrewarm.complete = true
        return
    end

    displayPrewarm.running = true
    ExwindTools.UI:StartFrameTask(DISPLAY_PREWARM_TASK, DISPLAY_PREWARM_BUDGET_MS, function()


        for _, owner in ipairs(jobs) do
            if InCombatLockdown() then
                CancelDisplayPrewarm()
                return
            end
            local object = owner:AcquirePrewarmObject()
            if not object then
                error("EXBoss display prewarm failed to acquire an object", 2)
            end
            displayPrewarm.held[#displayPrewarm.held + 1] = {
                owner = owner,
                object = object,
            }
            coroutine.yield()
        end


        while #displayPrewarm.held > 0 do
            local entry = table.remove(displayPrewarm.held)
            entry.owner:ReleasePrewarmObject(entry.object)
            if #displayPrewarm.held > 0 then coroutine.yield() end
        end
        displayPrewarm.complete = true
        displayPrewarm.running = false
    end, OnDisplayPrewarmError)
end

ExwindTools:RegisterEvent("PLAYER_ENTERING_WORLD", "ExBoss_DisplayRuntimePrewarmPEW", function()
    StartDisplayPrewarm()
end)

ExwindTools:RegisterEvent("PLAYER_REGEN_DISABLED", "ExBoss_DisplayRuntimePrewarmCombat", function()
    if displayPrewarm.running then CancelDisplayPrewarm() end
end)

ExwindTools:RegisterEvent("PLAYER_REGEN_ENABLED", "ExBoss_DisplayRuntimePrewarmResume", function()
    StartDisplayPrewarm()
end)


ExwindTools:RegisterEvent("PLAYER_ENTERING_WORLD", "ExBoss_PrewarmEncounterConfigs", function()
    local scheduler = ExBoss.Timeline and ExBoss.Timeline.Scheduler
    if not (scheduler and scheduler.PrewarmEncounterConfigs) then
        return
    end
    local instanceID = select(8, GetInstanceInfo())
    scheduler:PrewarmEncounterConfigs(instanceID)
end)

ExwindTools:RegisterEvent("ADDON_LOADED", "ExBoss_EncounterCVarGuardDBM", function(event, addonName)
    local name = tostring(addonName or ""):lower()
    if name == "dbm-core" or name == "dbm-gui" then
        ScheduleAllProtectedEncounterCVarRepairs()
    end
end)


ExwindTools:RegisterEvent("ENCOUNTER_START", "ExBoss_Init_EncStart", function(_, encounterID)
    if not IsCurrentBossSceneEnabled() then
        local scheduler = ExBoss and ExBoss.Timeline and ExBoss.Timeline.Scheduler
        if scheduler and scheduler.EndBoss then
            scheduler:EndBoss()
        end
        return
    end
    if ExBoss.Timeline and ExBoss.Timeline.Scheduler and ExBoss.Timeline.Scheduler.HandleEncounterStart then
        ExBoss.Timeline.Scheduler:HandleEncounterStart(encounterID, "exwind")
        return
    end
    if ExBoss.Timeline.Scheduler and ExBoss.Timeline.Scheduler.StartBoss then
        ExBoss.Timeline.Scheduler:StartBoss(encounterID)
    end
end)


ExwindTools:RegisterEvent("ENCOUNTER_END", "ExBoss_Init_EncEnd", function()
    if ExBoss.Timeline and ExBoss.Timeline.Scheduler and ExBoss.Timeline.Scheduler.HandleEncounterEnd then
        ExBoss.Timeline.Scheduler:HandleEncounterEnd("exwind")
        return
    end
    if ExBoss.Timeline.Scheduler and ExBoss.Timeline.Scheduler.EndBoss then
        ExBoss.Timeline.Scheduler:EndBoss()
    end
end)
