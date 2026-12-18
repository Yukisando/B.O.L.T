-- B.O.L.T Quest Chains (WoW: Forever)
-- A quest's tooltip says where it sits in its chain ("Quest chain: step 2 of 6"); hold Shift
-- for every step, done ones ticked. Shown on quests in the quest log, in the objective tracker
-- and on quest links. Chains come from QuestieDB (Core/QuestData.lua).

local ADDON_NAME, BOLT = ...

local QuestChains = {
    displayName = "Quest Chains",
}

function QuestChains:IsSupported()
    return BOLT.isForever
end

local CHAIN_COLOR = { 0.4, 0.73, 1 }
local DONE_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t "
local CURRENT_ICON = "|TInterface\\ChatFrame\\ChatFrameExpandArrow:12:12|t "
local LATER_ICON = "|TInterface\\COMMON\\Indicator-Gray:12:12|t "
local LOG_ICON = "|TInterface\\COMMON\\Indicator-Yellow:12:12|t "

-- The tooltip BOLT last added a chain to, so Shift can redraw it.
local shown

local function StepStatus(id)
    if C_QuestLog.IsQuestFlaggedCompleted(id) then return "done" end
    if C_QuestLog.GetLogIndexForQuestID(id) then
        return C_QuestLog.IsComplete(id) and "ready" or "log"
    end
    return "later"
end

-- Adds the chain lines for questID; false when it isn't part of a chain.
local function AddChain(tooltip, questID)
    if not QuestChains.active or type(questID) ~= "number" then return false end
    local data = BOLT.QuestData
    local chain = data:Chain(questID)
    QuestChains.lastHover = { questID = questID, length = chain and #chain or 0, time = GetTime() }
    if not chain then
        if data:IndexState() ~= "ready" or not data:Knows(questID) then return false end
        tooltip:AddLine("Not part of a quest chain", 0.5, 0.5, 0.5)
        return true
    end
    local step
    for i, id in ipairs(chain) do if id == questID then step = i end end
    if not step then return false end

    local r, g, b = unpack(CHAIN_COLOR)
    if not IsShiftKeyDown() then
        tooltip:AddLine(("Quest chain: step %d of %d"):format(step, #chain), r, g, b)
        tooltip:AddLine("Hold Shift for every step", 0.5, 0.5, 0.5)
        return true
    end
    tooltip:AddLine(" ")
    tooltip:AddLine(("Quest chain: step %d of %d"):format(step, #chain), r, g, b)
    for i, id in ipairs(chain) do
        local status = StepStatus(id)
        local icon, cr, cg, cb = LATER_ICON, 0.55, 0.55, 0.55
        if id == questID then
            icon, cr, cg, cb = CURRENT_ICON, 1, 0.82, 0
        elseif status == "done" then
            icon, cr, cg, cb = DONE_ICON, 0.45, 0.75, 0.45
        elseif status == "ready" or status == "log" then
            icon, cr, cg, cb = LOG_ICON, 1, 1, 1
        end
        local level = data:QuestLevel(id)
        local name = data:QuestName(id)
        if level and level > 0 then name = ("[%d] %s"):format(level, name) end
        tooltip:AddLine(("%s%d. %s%s"):format(icon, i, name, status == "ready" and " (ready to turn in)" or ""), cr, cg, cb)
    end
    return true
end

---------------------------------------------------------------------------
-- Where quest tooltips come from
---------------------------------------------------------------------------

local function OnLogTitleEnter(_, button, questID)
    if AddChain(GameTooltip, questID) then
        GameTooltip:Show()
        shown = { owner = button, redraw = function() QuestMapLogTitleButton_OnEnter(button) end }
    end
end

-- Blizzard's tracker shows a tooltip on a quest's name only in a group (party progress); solo,
-- BOLT opens one for quests that are part of a chain.
local function ShowTrackerTooltip(block, questID, inGroup)
    local data = BOLT.QuestData
    if not (QuestChains.active and data:IndexState() == "ready" and data:Knows(questID)) then return end
    if not (inGroup and GameTooltip:IsShown() and GameTooltip:GetOwner() == block) then
        GameTooltip:SetOwner(block, "ANCHOR_NONE")
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("TOPRIGHT", block, "TOPLEFT", -8, 0)
        GameTooltip:SetText(BOLT.QuestData:QuestName(questID), 1, 1, 1)
    end
    AddChain(GameTooltip, questID)
    GameTooltip:Show()
    shown = { owner = block, redraw = function() ShowTrackerTooltip(block, questID, false) end }
end

local function OnTrackerEnter(_, block, questID, inGroup)
    ShowTrackerTooltip(block, questID, inGroup)
end

-- Quest links (chat, other addons' SetHyperlink).
local function OnQuestTooltip(tooltip, data)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
    if data and AddChain(tooltip, data.id) then
        shown = { owner = tooltip:GetOwner(), tooltip = tooltip,
            redraw = function() if tooltip.RefreshData then tooltip:RefreshData() end end }
    end
end

local function OnModifier(_, _, key)
    if key ~= "LSHIFT" and key ~= "RSHIFT" or not shown then return end
    local tooltip = shown.tooltip or GameTooltip
    if tooltip:IsShown() and tooltip:GetOwner() == shown.owner then
        shown.redraw()
    else
        shown = nil
    end
end

-- /bolt chains: what the chain lookup sees, for every quest in the log.
function QuestChains:PrintDebug()
    local data = BOLT.QuestData
    local state, detail = data:IndexState()
    if state == "failed" then detail = tostring(detail)
    elseif type(detail) == "table" then
        detail = ("%s/%s quests read, %s links"):format(tostring(detail.done or 0), tostring(detail.quests), tostring(detail.links))
    end
    BOLT:Print(("Quest chains: module %s, QuestieDB %s, index %s%s"):format(self.active and "on" or "off",
        data:Lib() and "found" or "missing", state, detail and (" (" .. detail .. ")") or ""))
    if self.lastHover then
        print(("  last hover: quest %d, chain of %d, %.0fs ago"):format(self.lastHover.questID,
            self.lastHover.length, GetTime() - self.lastHover.time))
    else
        print("  last hover: none seen since login")
    end
    if not data:Lib() then return end
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if info and not info.isHeader and info.questID and info.questID > 0 then
            local id = info.questID
            local before, after = data:Links(id)
            local chain = data:Chain(id)
            print(("  %d %s: %s, before {%s}, after {%s}, chain %s"):format(id, info.title or "?",
                data:Knows(id) and "known" or "unknown", table.concat(before, ","), table.concat(after, ","),
                chain and #chain or "none"))
        end
    end
end

function QuestChains:OnInitialize()
    EventRegistry:RegisterCallback("QuestMapLogTitleButton.OnEnter", OnLogTitleEnter, self)
    EventRegistry:RegisterCallback("OnQuestBlockHeader.OnEnter", OnTrackerEnter, self)
    if TooltipDataProcessor and Enum.TooltipDataType and Enum.TooltipDataType.Quest then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Quest, OnQuestTooltip)
    end
    self.eventFrame = CreateFrame("Frame")
    self.eventFrame:SetScript("OnEvent", OnModifier)
end

function QuestChains:OnEnable()
    self.eventFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
    BOLT.QuestData:BuildIndex()
end

function QuestChains:OnDisable()
    self.eventFrame:UnregisterAllEvents()
    shown = nil
end

BOLT:RegisterModule("questChains", QuestChains)
