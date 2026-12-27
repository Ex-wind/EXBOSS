







ExBoss.Timeline.TimerEventEmitter = ExBoss.Timeline.TimerEventEmitter or {}
local Emitter = ExBoss.Timeline.TimerEventEmitter

local FIXED_AI_EVENT_SCHEDULED_EVENT   = "EXBOSS_FIXED_AI_EVENT_SCHEDULED"
local FIXED_AI_EVENT_FINISHED_EVENT    = "EXBOSS_FIXED_AI_EVENT_FINISHED"
local TIMER_FIVE_SEC_REMAINING_EVENT   = "EXBOSS_TIMER_FIVE_SEC_REMAINING"

local function SafeToNumber(v)
    local ok, n = pcall(tonumber, v)
    if ok then
        return n
    end
    return nil
end

function Emitter.PublishFixedAIEventScheduled(scheduler, timer, eventID, duration, observedAt, castTime, syncMode)
    if not (ExwindTools and type(ExwindTools.SendEvent) == "function") then
        return
    end
    local now = GetTime()
    ExwindTools:SendEvent(FIXED_AI_EVENT_SCHEDULED_EVENT, {
        encounterID = scheduler and scheduler._encounterID or nil,
        eventID = SafeToNumber(eventID),
        timerID = SafeToNumber(timer and timer.id),
        duration = SafeToNumber(duration),
        observedAt = SafeToNumber(observedAt),
        castTime = SafeToNumber(castTime),
        remaining = math.max(0, (SafeToNumber(castTime) or now) - now),
        source = "fixed_ai",
        syncMode = syncMode == true,
        spellID = SafeToNumber(timer and timer.spellID),
        spellIdentifier = SafeToNumber(timer and timer.spellIdentifier),
        displayName = tostring(timer and (timer.displayName or timer.baseDisplayName) or ""),
        occurrenceCount = SafeToNumber(timer and timer.occurrenceCount),
    })
end

function Emitter.PublishFixedAIEventFinished(scheduler, timer)
    if not (ExwindTools and type(ExwindTools.SendEvent) == "function") then
        return
    end
    local now = GetTime()
    ExwindTools:SendEvent(FIXED_AI_EVENT_FINISHED_EVENT, {
        encounterID = scheduler and scheduler._encounterID or nil,
        eventID = SafeToNumber(timer and timer.eventID),
        timerID = SafeToNumber(timer and timer.id),
        timelineEventID = SafeToNumber(timer and timer.fixedAITimelineEventID),
        fireAt = now,
        source = "fixed_ai",
        finishSource = "blizzard_timeline",
        spellID = SafeToNumber(timer and timer.spellID),
        spellIdentifier = SafeToNumber(timer and timer.spellIdentifier),
        displayName = tostring(timer and (timer.displayName or timer.baseDisplayName) or ""),
    })
end



function Emitter.PublishTimerFiveSecRemaining(timer, encounterID, remaining)
    if not (ExwindTools and type(ExwindTools.SendEvent) == "function") then
        return
    end
    ExwindTools:SendEvent(TIMER_FIVE_SEC_REMAINING_EVENT, {
        timerID     = timer.id,
        eventID     = SafeToNumber(timer.eventID),
        encounterID = encounterID,
        remaining   = remaining,
        castTime    = timer.castTime,
        source      = timer.source,
        spellID     = SafeToNumber(timer.spellID),
        displayName = timer.displayName,
    })
end
