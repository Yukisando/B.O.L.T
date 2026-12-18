-- B.O.L.T Quest Items (WoW: Forever)
-- On the tooltip of a quest-related item you carry: whether a quest in your log still needs it
-- ("Needed for: <quest>") or it's safe to throw away. Quest-type items always get a line; any
-- other item only when a quest in the log needs it or it starts a quest.
-- What the log needs comes from QuestieDB's quest data and, for quests it doesn't know, the
-- names of item objectives in the log ("Gnoll Paw: 3/8").

local ADDON_NAME, BOLT = ...

local QuestItems = {
    displayName = "Quest Items",
}

function QuestItems:IsSupported()
    return BOLT.isForever
end

local QUEST_ITEM_CLASS = Enum.ItemClass and Enum.ItemClass.Questitem or 12

local neededByID, neededByName = {}, {}
local dirty = true

local function Note(map, key, questID)
    if not key then return end
    local list = map[key]
    if not list then list = {}; map[key] = list end
    for _, id in ipairs(list) do if id == questID then return end end
    list[#list + 1] = questID
end

local function Rebuild()
    dirty = false
    wipe(neededByID)
    wipe(neededByName)
    local data = BOLT.QuestData
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        local questID = info and not info.isHeader and info.questID
        if questID and questID > 0 then
            for _, itemID in ipairs(data:QuestItems(questID)) do Note(neededByID, itemID, questID) end
            for _, objective in ipairs(C_QuestLog.GetQuestObjectives(questID) or {}) do
                if objective.type == "item" and objective.text then
                    Note(neededByName, objective.text:match("^(.-):%s*%d+%s*/%s*%d+") or objective.text, questID)
                end
            end
        end
    end
end

local function QuestList(ids)
    local names = {}
    for i = 1, math.min(#ids, 3) do names[i] = BOLT.QuestData:QuestName(ids[i]) end
    local text = table.concat(names, ", ")
    if #ids > 3 then text = text .. (" and %d more"):format(#ids - 3) end
    return text
end

local function OnItemTooltip(tooltip, data)
    if not QuestItems.active or tooltip ~= GameTooltip or not data or type(data.id) ~= "number" then return end
    local itemID = data.id
    if C_Item.GetItemCount(itemID) == 0 then return end
    if dirty then Rebuild() end

    local name = C_Item.GetItemInfo(itemID)
    local needed = neededByID[itemID] or (name and neededByName[name])
    if needed then
        tooltip:AddLine("Needed for: " .. QuestList(needed), 1, 0.82, 0, true)
        return
    end

    -- Without the database a letter you carry for a quest looks unused: never call anything safe then.
    local questData = BOLT.QuestData
    if not questData:Lib() then return end
    local related, starts = questData:ItemQuests(itemID)
    -- Trade goods some quest also wants (cloth, herbs) stay quiet unless the log needs them.
    local classID = select(6, C_Item.GetItemInfoInstant(itemID))
    if classID ~= QUEST_ITEM_CLASS and not starts then return end

    if starts and questData:IsForPlayer(starts) and not C_QuestLog.IsQuestFlaggedCompleted(starts)
        and not C_QuestLog.GetLogIndexForQuestID(starts) then
        tooltip:AddLine("Starts a quest: " .. questData:QuestName(starts), 1, 0.82, 0, true)
        return
    end
    -- A quest you haven't picked up yet that will want it.
    local later = {}
    for _, id in ipairs(related or {}) do
        if questData:IsForPlayer(id) and not C_QuestLog.IsQuestFlaggedCompleted(id) then later[#later + 1] = id end
    end
    if #later > 0 then
        tooltip:AddLine("Not needed yet: used by " .. QuestList(later) .. ", not in your log", 1, 0.6, 0.2, true)
        return
    end
    tooltip:AddLine("Safe to discard: no quest in your log needs it", 0.3, 0.9, 0.3, true)
end

function QuestItems:OnInitialize()
    if TooltipDataProcessor and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnItemTooltip)
    end
    self.eventFrame = CreateFrame("Frame")
    self.eventFrame:SetScript("OnEvent", function() dirty = true end)
end

function QuestItems:OnEnable()
    dirty = true
    self.eventFrame:RegisterEvent("QUEST_LOG_UPDATE")
end

function QuestItems:OnDisable()
    self.eventFrame:UnregisterAllEvents()
end

BOLT:RegisterModule("questItems", QuestItems)
