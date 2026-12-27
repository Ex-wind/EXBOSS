





ExBoss = ExBoss or {}
if ExBoss._moduleRegistryInstalled == true then
    return
end
ExBoss._moduleRegistryInstalled = true









ExBoss.ModuleList = {

    { Key = "ExBoss.Tools.MythicCast",       Name = "大米怪物施法",   PanelTab = "mythiccast" },
    { Key = "ExBoss.Tools.InterruptTracker", Name = "队友打断监控",   PanelTab = "interrupttracker" },
}

ExBoss.ModuleIndexByKey = {}
for i, meta in ipairs(ExBoss.ModuleList) do
    ExBoss.ModuleIndexByKey[meta.Key] = i
end



_G.EXBOSS12S2 = _G.EXBOSS12S2 or {}
local db = _G.EXBOSS12S2
db.LoadByKey = db.LoadByKey or {}

for _, meta in ipairs(ExBoss.ModuleList) do
    if db.LoadByKey[meta.Key] == nil then
        db.LoadByKey[meta.Key] = (meta.DefaultEnabled ~= false)
    end
end






function ExBoss:IsModuleEnabled(moduleKey)



    return db.LoadByKey[moduleKey] ~= false
end




function ExBoss:GetModuleMeta(moduleKey)
    local idx = self.ModuleIndexByKey[moduleKey]
    return idx and self.ModuleList[idx] or nil
end
