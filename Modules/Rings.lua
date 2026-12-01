-- B.O.L.T Rings Module (2026-12-01)
-- Hold a key and a ring of round buttons opens around the cursor; move the mouse toward one and
-- let go of the key to use it. Letting go without moving uses the first one (the top slot).
-- One ring so far: Quest Items (usable quest items in your bags, the super-tracked quest's first).
--
-- Addons can't use items from their own code, so the key clicks a secure action button
-- (binding "CLICK BOLTQuestRingButton:LeftButton"). Its restricted snippet notes the cursor on
-- the press and, on the release, picks the slot in the cursor's direction and sets the button's
-- item before the click goes through: works in combat. The ring you see is a plain frame that
-- does the same maths; its item list only changes out of combat, together with the secure one.

local ADDON_NAME, BOLT = ...

local Rings = {
    displayName = "Rings",
}

local BUTTON_NAME = "BOLTQuestRingButton"
Rings.BINDING = "CLICK " .. BUTTON_NAME .. ":LeftButton"

local SLOT_SIZE = 40      -- slot art size in UIParent units
local SLOT_SPACING = 50   -- distance between slot centres along the ring
local MIN_RADIUS = 66
local DEAD_ZONE = 22      -- cursor this close to the centre on release = the first slot
local MAX_SLOTS = 16

local FOREVER_GLOW = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
local FOREVER_DISC = "Interface\\Minimap\\UI-Minimap-Background"

local function RadiusFor(count)
    return math.max(MIN_RADIUS, count * SLOT_SPACING / (2 * math.pi))
end

-- Slot i sits at 90 - (i - 1) * 360 / n degrees: the first at the top, then clockwise.
-- Same rule as the secure snippet below; keep the two in step.
local function SlotForOffset(dx, dy, count)
    if count == 0 then return nil end
    if dx * dx + dy * dy < DEAD_ZONE * DEAD_ZONE then return 1 end
    local angle = math.deg(math.atan2(dy, dx))
    local step = 360 / count
    return math.floor(((90 - angle) % 360) / step + 0.5) % count + 1
end

-- Restricted code (runs in combat). WoW's global atan2 returns degrees.
local CLICK_SNIPPET = ([[
    if down then
        local x, y = screen:GetMousePosition()
        ox, oy = x, y
        self:SetAttribute("type", nil)
        self:CallMethod("OpenRing")
        return false
    end
    self:CallMethod("CloseRing")
    local count = self:GetAttribute("count") or 0
    if not ox or count == 0 then
        ox, oy = nil, nil
        return false
    end
    local x, y = screen:GetMousePosition()
    local dx = ((x or ox) - ox) * screen:GetWidth()
    local dy = ((y or oy) - oy) * screen:GetHeight()
    ox, oy = nil, nil
    local pick = 1
    if dx * dx + dy * dy >= %d then
        local step = 360 / count
        pick = floor(((90 - atan2(dy, dx)) %% 360) / step + 0.5) %% count + 1
    end
    self:SetAttribute("type", "item")
    self:SetAttribute("item", self:GetAttribute("item" .. pick))
]]):format(DEAD_ZONE * DEAD_ZONE)

---------------------------------------------------------------------------
-- Quest items
---------------------------------------------------------------------------

local function ItemIDFromLink(link)
    if not link then return nil end
    return (C_Item.GetItemInfoInstant(link))
end

local function InBags(itemID)
    return itemID and C_Item.GetItemCount(itemID) > 0
end

local function QuestItemForLogIndex(index)
    if not (index and GetQuestLogSpecialItemInfo) then return nil end
    return ItemIDFromLink(GetQuestLogSpecialItemInfo(index))
end

-- Usable quest items: the super-tracked quest's item first, then every quest's item in quest log
-- order, then anything else in the bags that is a quest item with a Use effect or starts a quest.
local function CollectQuestItems()
    local items, seen = {}, {}
    local function Add(itemID)
        if itemID and not seen[itemID] and InBags(itemID) and #items < MAX_SLOTS then
            seen[itemID] = true
            table.insert(items, itemID)
        end
    end

    local superTracked = C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID and C_SuperTrack.GetSuperTrackedQuestID()
    if superTracked and superTracked ~= 0 then
        Add(QuestItemForLogIndex(C_QuestLog.GetLogIndexForQuestID(superTracked)))
    end
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        Add(QuestItemForLogIndex(index))
    end

    local questClass = Enum.ItemClass and Enum.ItemClass.Questitem or 12
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local itemID = C_Container.GetContainerItemID(bag, slot)
            if itemID and not seen[itemID] then
                local quest = C_Container.GetContainerItemQuestInfo(bag, slot)
                local startsQuest = quest and quest.questID and not quest.isActive
                local isQuest = (quest and (quest.isQuestItem or quest.questID))
                    or select(6, C_Item.GetItemInfoInstant(itemID)) == questClass
                if startsQuest or (isQuest and C_Item.GetItemSpell(itemID)) then
                    Add(itemID)
                end
            end
        end
    end
    return items
end

---------------------------------------------------------------------------
-- The ring you see
---------------------------------------------------------------------------

function Rings:CreateSlot(index)
    local ring = self.ring
    local slot = BOLT.ButtonUtils:CreateIconButton(nil, ring, 134400, { iconScale = SLOT_SIZE / 25 })
    slot:EnableMouse(false)
    slot:SetScript("OnClick", nil)

    local glow = slot:CreateTexture(nil, "OVERLAY", nil, 2)
    glow:SetTexture(FOREVER_GLOW)
    glow:SetBlendMode("ADD")
    glow:SetSize(SLOT_SIZE * 0.95, SLOT_SIZE * 0.95)
    glow:SetPoint("CENTER")
    glow:Hide()
    slot.glow = glow

    local count = slot:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", slot.icon, "BOTTOMRIGHT", 4, -2)
    slot.count = count

    self.slots[index] = slot
    return slot
end

function Rings:CreateRing()
    local ring = CreateFrame("Frame", "BOLTRingFrame", UIParent)
    ring:SetFrameStrata("DIALOG")
    ring:SetSize(1, 1)
    ring:EnableMouse(false)
    ring:Hide()
    self.ring = ring
    self.slots = {}

    local hub = ring:CreateTexture(nil, "BACKGROUND")
    hub:SetTexture(FOREVER_DISC)
    hub:SetSize(14, 14)
    hub:SetPoint("CENTER")
    hub:SetAlpha(0.7)
    ring.hub = hub

    local label = ring:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("TOP", hub, "BOTTOM", 0, -4)
    label:SetWidth(110)
    label:SetWordWrap(true)
    label:SetMaxLines(2)
    label:SetShadowOffset(1, -1)
    ring.label = label

    ring:SetScript("OnUpdate", function(_, elapsed) self:OnRingUpdate(elapsed) end)
end

function Rings:LayoutSlots()
    local items = self.shownItems
    local count = #items
    local radius = RadiusFor(count)
    for index, itemID in ipairs(items) do
        local slot = self.slots[index] or self:CreateSlot(index)
        local angle = math.rad(90 - (index - 1) * 360 / count)
        slot.offsetX, slot.offsetY = radius * math.cos(angle), radius * math.sin(angle)
        self:PlaceSlot(slot, 1)
        slot.icon:SetTexture(C_Item.GetItemIconByID(itemID) or 134400)
        slot.itemID = itemID
        slot:Show()
    end
    for index = count + 1, #self.slots do
        self.slots[index]:Hide()
        self.slots[index].itemID = nil
    end
end

-- Anchor offsets are in the slot's own (scaled) units: divide so a grown slot stays put.
function Rings:PlaceSlot(slot, scale)
    slot:SetScale(scale)
    slot:ClearAllPoints()
    slot:SetPoint("CENTER", self.ring, "CENTER", slot.offsetX / scale, slot.offsetY / scale)
end

function Rings:RefreshSlotStates()
    for _, slot in ipairs(self.slots) do
        local itemID = slot.itemID
        if itemID and slot:IsShown() then
            local count = C_Item.GetItemCount(itemID, false, true)
            slot.count:SetText(count > 1 and count or "")
            local start, duration, enabled = C_Container.GetItemCooldown(itemID)
            BOLT.ButtonUtils:SetButtonCooldown(slot, start, duration, enabled)
            slot.icon:SetDesaturated(count == 0)
        end
    end
end

function Rings:Select(index)
    if self.selected == index then return end
    self.selected = index
    for i, slot in ipairs(self.slots) do
        local on = i == index
        slot.glow:SetShown(on)
        if slot.offsetX then self:PlaceSlot(slot, on and 1.15 or 1) end
        BOLT.ButtonUtils:SetBorderActive(slot, on)
    end
    local itemID = index and self.shownItems[index]
    local name = itemID and C_Item.GetItemNameByID(itemID)
    self.ring.label:SetText(name or "")
    self.ring.label:SetTextColor(1, 0.82, 0)
end

local function CursorInUIParent()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    return x / scale, y / scale
end

function Rings:OnRingUpdate(elapsed)
    if self.fadeIn < 1 then
        self.fadeIn = math.min(1, self.fadeIn + elapsed / 0.08)
        self.ring:SetAlpha(self.fadeIn)
    end
    local x, y = CursorInUIParent()
    self:Select(SlotForOffset(x - self.originX, y - self.originY, #self.shownItems))
end

-- Called from the secure snippet (CallMethod) on the key press and release.
function Rings:OpenRing()
    if not self.active then return end
    local ring = self.ring
    self.originX, self.originY = CursorInUIParent()
    ring:ClearAllPoints()
    ring:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.originX, self.originY)
    self.selected = false
    self.fadeIn = 0
    ring:SetAlpha(0)

    if #self.shownItems == 0 then
        self:Select(nil)
        ring.label:SetText("No quest items")
        ring.label:SetTextColor(0.6, 0.6, 0.6)
    else
        self:RefreshSlotStates()
        self:Select(1)
    end
    ring:Show()
end

function Rings:CloseRing()
    self.ring:Hide()
end

---------------------------------------------------------------------------
-- Secure button and item list
---------------------------------------------------------------------------

function Rings:CreateButton()
    -- Full-screen protected frame: the snippet reads the cursor through it (GetMousePosition
    -- needs a protected frame in combat). Plain frames don't take the mouse, so it blocks nothing.
    local screen = CreateFrame("Frame", "BOLTRingScreen", UIParent, "SecureFrameTemplate")
    screen:SetAllPoints(UIParent)

    local button = CreateFrame("Button", BUTTON_NAME, UIParent, "SecureActionButtonTemplate, SecureHandlerBaseTemplate")
    button:SetSize(1, 1)
    button:SetPoint("CENTER")
    button:EnableMouse(false)
    button:RegisterForClicks("AnyDown", "AnyUp")
    -- The item is used on the release, whatever ActionButtonUseKeyDown says.
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("count", 0)
    button.OpenRing = function() self:OpenRing() end
    button.CloseRing = function() self:CloseRing() end

    SecureHandlerSetFrameRef(button, "screen", screen)
    SecureHandlerExecute(button, [[ screen = self:GetFrameRef("screen") ]])
    SecureHandlerWrapScript(button, "OnClick", button, CLICK_SNIPPET)
    self.button = button
end

local function SameList(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

-- Attributes on a secure button can't change in combat: the list waits for combat to end.
function Rings:Apply()
    self.refreshQueued = false
    if InCombatLockdown() then
        self.pending = true
        return
    end
    self.pending = false

    local items = self.active and CollectQuestItems() or {}
    if SameList(items, self.shownItems) then return end
    self.shownItems = items

    local button = self.button
    for index = 1, MAX_SLOTS do
        button:SetAttribute("item" .. index, items[index] and ("item:" .. items[index]) or nil)
    end
    button:SetAttribute("count", #items)
    self:LayoutSlots()
end

function Rings:QueueRefresh()
    if self.refreshQueued then return end
    self.refreshQueued = true
    C_Timer.After(0.2, function() self:Apply() end)
end

function Rings:OnEvent(event)
    if event == "PLAYER_REGEN_ENABLED" then
        if self.pending then self:Apply() end
    elseif event == "BAG_UPDATE_COOLDOWN" then
        if self.ring:IsShown() then self:RefreshSlotStates() end
    else
        self:QueueRefresh()
    end
end

function Rings:OnInitialize()
    self.shownItems = {}
    self:CreateRing()
    self:CreateButton()
    self.eventFrame = CreateFrame("Frame")
    self.eventFrame:SetScript("OnEvent", function(_, event) self:OnEvent(event) end)
end

local EVENTS = {
    "BAG_UPDATE_DELAYED",
    "QUEST_LOG_UPDATE",
    "SUPER_TRACKING_CHANGED",
    "GET_ITEM_INFO_RECEIVED",
    "BAG_UPDATE_COOLDOWN",
    "PLAYER_REGEN_ENABLED",
}

function Rings:OnEnable()
    for _, event in ipairs(EVENTS) do
        self.eventFrame:RegisterEvent(event)
    end
    self:Apply()
end

function Rings:OnDisable()
    self.eventFrame:UnregisterAllEvents()
    self.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    self.ring:Hide()
    self:Apply()
end

BOLT:RegisterModule("rings", Rings)
