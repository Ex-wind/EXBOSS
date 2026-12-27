






_G.EXBossData = _G.EXBossData or {}





local Rules = {
    {

        eventID = 867,
        severity = 1,
        windowBefore = 1,
        windowAfter = 3,
        spellID = 372851,
        duration = 4.5,
    },
}

_G.EXBossData.EncounterWarningRules = Rules

function _G.EXBossData.GetEncounterWarningRules()
    return Rules
end

function _G.EXBossData.HasEncounterWarningRule(encounterID, eventID)
    local eid = tonumber(eventID)
    local encounter = encounterID ~= nil and tonumber(encounterID) or nil
    if not eid then
        return false
    end
    for _, rule in ipairs(Rules) do
        if type(rule) == "table" and tonumber(rule.eventID) == eid then
            local ruleEncounter = rule.encounterID ~= nil and tonumber(rule.encounterID) or nil
            if ruleEncounter == nil or ruleEncounter == encounter then
                return true
            end
        end
    end
    return false
end
