-- B.O.L.T Zone Quest Tracking (WoW: Forever)
-- The objective tracker follows you: it shows the quests you can work on in the zone you're in
-- (an objective's mobs, objects or items are here, or a finished quest's turn-in is here), and
-- drops the others. Where they are comes from QuestieDB; without it, a quest counts when it sits
-- under this zone's header in the quest log.
--
-- Quests you track or untrack yourself win: one you track by hand stays tracked in every zone
-- until you untrack it, and one of this zone's quests you untrack stays off until you change zone.
-- Your own clicks are told apart from BOLT's and the game's by hooking the watch functions. The
-- game also calls them itself (autoQuestWatch): on QUEST_ACCEPTED and on QUEST_WATCH_UPDATE, when
-- a quest's objectives progress. Those adds come in the same frame as the event, so a call is
-- judged a frame later, once the event has been seen.

local ADDON_NAME, BOLT = ...

local ZoneQuests = {
    displayName = "Zone Quest Tracking",
}

function ZoneQuests:IsSupported()
    return BOLT.isForever
end

local UPDATE_DELAY = 0.5
local GAME_GRACE = 1

local changing = false
local pending = false
local dismissed = {}
local questEventAt = {}

local function Manual()
    local manual = BOLT:GetConfig("zoneQuests", "manual")
    if type(manual) ~= "table" then
        manual = {}
        BOLT:SetConfig(manual, "zoneQuests", "manual")
    end
    return manual
end

local function MaxWatches()
    return Constants and Constants.QuestWatchConsts and Constants.QuestWatchConsts.MAX_QUEST_WATCHES or 25
end

-- Quests in the log with the zone header each one sits under.
local function LogQuests()
    local quests = {}
    local header
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if info then
            if info.isHeader then
                header = info.title
            elseif info.questID and info.questID > 0 and not info.isHidden and not info.isTask and not info.isBounty then
                quests[#quests + 1] = { id = info.questID, header = header }
            end
        end
    end
    return quests
end

local function IsHere(quest, here)
    local data = BOLT.QuestData
    local areas = data:QuestAreas(quest.id, C_QuestLog.IsComplete(quest.id))
    if areas then
        for areaID in pairs(areas) do
            local name = data:AreaName(areaID)
            if name and here[name] then return true end
        end
        return false
    end
    return quest.header ~= nil and here[quest.header] == true
end

function ZoneQuests:Update()
    pending = false
    if not self.active then return end

    local here = BOLT.QuestData:CurrentZoneNames()
    local manual = Manual()
    local inLog, want = {}, {}
    for _, quest in ipairs(LogQuests()) do
        inLog[quest.id] = true
        if IsHere(quest, here) then want[#want + 1] = quest.id end
    end

    local watched, count = {}, 0
    for i = 1, C_QuestLog.GetNumQuestWatches() do
        local id = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
        if id then watched[id] = true end
    end

    local wanted = {}
    for _, id in ipairs(want) do wanted[id] = true end

    changing = true
    for id in pairs(watched) do
        if not wanted[id] and not manual[id] and inLog[id] then
            C_QuestLog.RemoveQuestWatch(id)
            watched[id] = nil
        end
    end
    for _ in pairs(watched) do count = count + 1 end
    for _, id in ipairs(want) do
        if count >= MaxWatches() then break end
        if not watched[id] and not dismissed[id] then
            C_QuestLog.AddQuestWatch(id)
            count = count + 1
        end
    end
    changing = false
end

function ZoneQuests:QueueUpdate()
    if pending or not self.active then return end
    pending = true
    C_Timer.After(UPDATE_DELAY, function() self:Update() end)
end

-- A watch change made by a click (quest log, tracker, map) rather than by BOLT or the game.
local function OnWatchCall(questID, added)
    if changing or not ZoneQuests.active or type(questID) ~= "number" then return end
    C_Timer.After(0, function()
        local event = questEventAt[questID]
        if added and event and GetTime() - event < GAME_GRACE then return end
        local manual = Manual()
        if added then
            manual[questID], dismissed[questID] = true, nil
        else
            manual[questID], dismissed[questID] = nil, true
        end
    end)
end

function ZoneQuests:OnInitialize()
    hooksecurefunc(C_QuestLog, "AddQuestWatch", function(questID) OnWatchCall(questID, true) end)
    hooksecurefunc(C_QuestLog, "RemoveQuestWatch", function(questID) OnWatchCall(questID, false) end)

    self.eventFrame = CreateFrame("Frame")
    self.eventFrame:SetScript("OnEvent", function(_, event, questID)
        if event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD" then
            wipe(dismissed)
        elseif (event == "QUEST_ACCEPTED" or event == "QUEST_WATCH_UPDATE") and questID then
            questEventAt[questID] = GetTime()
        elseif event == "QUEST_REMOVED" and questID then
            Manual()[questID], dismissed[questID], questEventAt[questID] = nil, nil, nil
        end
        self:QueueUpdate()
    end)
end

local EVENTS = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
    "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_WATCH_UPDATE", "QUEST_REMOVED" }

function ZoneQuests:OnEnable()
    for _, event in ipairs(EVENTS) do self.eventFrame:RegisterEvent(event) end
    self:QueueUpdate()
end

function ZoneQuests:OnDisable()
    self.eventFrame:UnregisterAllEvents()
end

BOLT:RegisterModule("zoneQuests", ZoneQuests)
