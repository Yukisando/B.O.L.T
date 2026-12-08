-- B.O.L.T Rings Module (2026-12-01)
-- Hold a key and a ring of round buttons opens around the cursor; move the mouse toward one and
-- let go of the key to use it. Letting go without moving uses the first one (the top slot).
-- Right-click while holding the key dismisses the ring without using anything.
-- One ring so far: Quest Items (usable quest items in your bags, the super-tracked quest's first).
--
-- Addons can't use items from their own code, so the key clicks a secure action button
-- (binding "CLICK BOLTQuestRingButton:LeftButton"). Its restricted snippet notes the cursor on
-- the press and, on the release, picks the slot in the cursor's direction: works in combat. The
-- ring you see is a plain frame that does the same maths; its list only changes out of combat,
-- together with the secure one.
--
-- How the pick is used (the way OPie does it, 2026-12-08): the ring button is a press-and-hold
-- button, so the key's release runs its "typerelease" action, a one-line macro
-- "/click BOLTRingRunner sN 1". That presses the hidden runner as a key DOWN, and the runner
-- holds each slot's action as "type-sN" / "item-sN" attributes. Using the item straight from the
-- key-up click (as before) made ground-targeted quest items land at the cursor at once ("Invalid
-- target", "Out of range") instead of showing their circle; through the runner they behave like
-- a click in the bags. Slots are generic actions ({ type = "item", item = ... }), so other rings
-- (custom ones later) only need to give their own list.

local ADDON_NAME, BOLT = ...

local Rings = {
    displayName = "Rings",
}

local BUTTON_NAME = "BOLTQuestRingButton"
local RUNNER_NAME = "BOLTRingRunner"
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
        cancelled = nil
        catcher:Show()
        self:SetAttribute("typerelease", nil)
        self:CallMethod("OpenRing")
        return false
    end
    catcher:Hide()
    self:CallMethod("CloseRing")
    local count = self:GetAttribute("count") or 0
    if cancelled or not ox or count == 0 then
        ox, oy, cancelled = nil, nil, nil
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
    -- The release runs "typerelease": press the runner's slot as a key down.
    self:SetAttribute("typerelease", "macro")
    self:SetAttribute("macrotext", "/click %s s" .. pick .. " 1")
]]):format(DEAD_ZONE * DEAD_ZONE, RUNNER_NAME)

-- Right-click while the ring is open dismisses it: the release then uses nothing.
local CANCEL_SNIPPET = [[
    if button == "RightButton" and ox and not cancelled then
        cancelled = true
        ringButton:CallMethod("CancelRing")
    end
    return false
]]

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
-- Everything moves from one OnUpdate: slots swirl out from the cursor one after another with a
-- little overshoot, the aimed slot grows and glows while the others shrink back, a gold pointer
-- swings toward your aim, and on release the used item pops while the rest fold back in.

local OPEN_TIME = 0.22     -- each slot's fly-out
local OPEN_STAGGER = 0.022 -- delay between slots (capped so big rings still open fast)
local SWIRL = 45           -- degrees a slot turns while flying out
local CLOSE_TIME = 0.2
local SELECTED_SCALE, IDLE_SCALE = 1.22, 0.92
local IDLE_ALPHA = 0.7

local function EaseOutBack(t)
    local c = 1.9
    t = t - 1
    return 1 + (c + 1) * t * t * t + c * t * t
end

local function EaseOutCubic(t)
    t = 1 - t
    return 1 - t * t * t
end

local function Approach(current, target, elapsed, speed)
    return current + (target - current) * (1 - math.exp(-elapsed * speed))
end

local function SlotAngle(index, count)
    return 90 - (index - 1) * 360 / count
end

local function PlaySoundKit(key)
    if BOLT:GetConfig("rings", "sounds") == false then return end
    local id = SOUNDKIT and SOUNDKIT[key]
    if id then PlaySound(id) end
end

function Rings:CreateSlot(index)
    local ring = self.ring
    local slot = BOLT.ButtonUtils:CreateIconButton(nil, ring, 134400, { iconScale = SLOT_SIZE / 25 })
    slot:EnableMouse(false)
    slot:SetScript("OnClick", nil)

    local glow = slot:CreateTexture(nil, "OVERLAY", nil, 2)
    glow:SetTexture(FOREVER_GLOW)
    glow:SetBlendMode("ADD")
    glow:SetSize(SLOT_SIZE * 1.05, SLOT_SIZE * 1.05)
    glow:SetPoint("CENTER")
    glow:SetAlpha(0)
    slot.glow = glow

    local count = slot:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", slot.icon, "BOTTOMRIGHT", 4, -2)
    slot.count = count

    slot.scale, slot.alpha, slot.glowAlpha = 1, 1, 0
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

    -- Soft dark halo behind the slots.
    local halo = ring:CreateTexture(nil, "BACKGROUND", nil, -1)
    halo:SetTexture(FOREVER_DISC)
    halo:SetPoint("CENTER")
    ring.halo = halo

    local hub = ring:CreateTexture(nil, "BACKGROUND", nil, 1)
    hub:SetTexture(FOREVER_DISC)
    hub:SetSize(16, 16)
    hub:SetPoint("CENTER")
    ring.hub = hub

    local hubGlow = ring:CreateTexture(nil, "ARTWORK")
    hubGlow:SetTexture(FOREVER_GLOW)
    hubGlow:SetBlendMode("ADD")
    hubGlow:SetSize(22, 22)
    hubGlow:SetPoint("CENTER")
    ring.hubGlow = hubGlow

    -- Pointer: a gold spoke from the hub to a glowing bead that swings toward your aim.
    local spoke = ring:CreateLine(nil, "ARTWORK")
    spoke:SetColorTexture(1, 0.82, 0.25, 0.55)
    spoke:SetThickness(2)
    spoke:SetStartPoint("CENTER", ring)
    ring.spoke = spoke

    local bead = ring:CreateTexture(nil, "OVERLAY")
    bead:SetTexture(FOREVER_GLOW)
    bead:SetBlendMode("ADD")
    bead:SetSize(18, 18)
    ring.bead = bead

    local label = ring:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetWidth(120)
    label:SetWordWrap(true)
    label:SetMaxLines(2)
    label:SetShadowOffset(1, -1)
    ring.label = label

    ring:SetScript("OnUpdate", function(_, elapsed) self:OnRingUpdate(elapsed) end)
end

function Rings:LayoutSlots()
    local items = self.shownItems
    local count = #items
    self.radius = RadiusFor(count)
    for index, itemID in ipairs(items) do
        local slot = self.slots[index] or self:CreateSlot(index)
        slot.angle = SlotAngle(index, count)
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
function Rings:PlaceSlot(slot, scale, distance, angle)
    scale = math.max(scale, 0.05)
    local radians = math.rad(angle)
    slot:SetScale(scale)
    slot:ClearAllPoints()
    slot:SetPoint("CENTER", self.ring, "CENTER",
        distance * math.cos(radians) / scale, distance * math.sin(radians) / scale)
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
    local first = self.selected == false
    self.selected = index
    for i, slot in ipairs(self.slots) do
        BOLT.ButtonUtils:SetBorderActive(slot, i == index)
    end
    local itemID = index and self.shownItems[index]
    local name = itemID and C_Item.GetItemNameByID(itemID)
    local label = self.ring.label
    label:SetText(name or "")
    label:SetTextColor(1, 0.82, 0)
    self.labelFade = 0
    if index and not first then PlaySoundKit("IG_MAINMENU_OPTION_CHECKBOX_ON") end
end

local function CursorInUIParent()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    return x / scale, y / scale
end

function Rings:UpdatePointer(elapsed, dx, dy)
    local ring = self.ring
    local count = #self.shownItems
    if count == 0 or self.closing then
        self.pointerAlpha = Approach(self.pointerAlpha, 0, elapsed, 20)
    else
        local target = SlotAngle(self.selected or 1, count)
        local delta = (target - self.pointerAngle + 180) % 360 - 180
        self.pointerAngle = Approach(self.pointerAngle, self.pointerAngle + delta, elapsed, 22)
        -- Faint while the cursor rests in the middle (first slot by default), bright once you aim.
        local aiming = math.min(1, math.sqrt(dx * dx + dy * dy) / (DEAD_ZONE * 1.5))
        self.pointerAlpha = Approach(self.pointerAlpha, 0.35 + 0.65 * aiming, elapsed, 14)
    end
    local reach = (self.radius - SLOT_SIZE * 0.75) * self.openEase
    local radians = math.rad(self.pointerAngle)
    local x, y = reach * math.cos(radians), reach * math.sin(radians)
    ring.bead:ClearAllPoints()
    ring.bead:SetPoint("CENTER", ring, "CENTER", x, y)
    ring.bead:SetAlpha(self.pointerAlpha)
    ring.spoke:SetEndPoint("CENTER", ring, x, y)
    ring.spoke:SetAlpha(self.pointerAlpha * 0.8)
end

function Rings:OnRingUpdate(elapsed)
    local ring = self.ring
    self.clock = self.clock + elapsed
    local clock = self.clock
    local count = #self.shownItems

    local closeEase = 0
    if self.closing then
        self.closeTime = self.closeTime + elapsed
        closeEase = EaseOutCubic(math.min(1, self.closeTime / CLOSE_TIME))
        if self.closeTime >= CLOSE_TIME then
            ring:Hide()
            return
        end
    end

    local x, y = CursorInUIParent()
    local dx, dy = x - self.originX, y - self.originY
    if not self.closing then
        self:Select(SlotForOffset(dx, dy, count))
    end

    self.openEase = EaseOutCubic(math.min(1, clock / OPEN_TIME))
    local fade = self.openEase * (1 - closeEase)

    ring.halo:SetAlpha(0.4 * fade)
    local haloSize = count > 0 and (self.radius * 2 + SLOT_SIZE * 1.6) * (0.55 + 0.45 * self.openEase + 0.1 * closeEase) or 1
    ring.halo:SetSize(haloSize, haloSize)
    ring.hub:SetAlpha(0.8 * fade)
    ring.hubGlow:SetAlpha((0.25 + 0.15 * math.sin(clock * 5)) * fade)

    -- Item name under the hub, fading and sliding in on each change.
    self.labelFade = math.min(1, self.labelFade + elapsed / 0.12)
    ring.label:ClearAllPoints()
    ring.label:SetPoint("TOP", ring.hub, "BOTTOM", 0, -4 - 4 * (1 - self.labelFade))
    ring.label:SetAlpha(self.labelFade * fade)

    self:UpdatePointer(elapsed, dx, dy)

    local stagger = math.min(OPEN_STAGGER, 0.15 / math.max(1, count))
    for index = 1, count do
        local slot = self.slots[index]
        local selected = index == self.selected
        local t = math.max(0, math.min(1, (clock - (index - 1) * stagger) / OPEN_TIME))
        local out = EaseOutBack(t)

        slot.scale = Approach(slot.scale, selected and SELECTED_SCALE or IDLE_SCALE, elapsed, 18)
        slot.alpha = Approach(slot.alpha, selected and 1 or IDLE_ALPHA, elapsed, 14)
        local pulse = 0.75 + 0.25 * math.sin(clock * 7)
        slot.glowAlpha = Approach(slot.glowAlpha, selected and pulse or 0, elapsed, 16)

        local scale, distance, alpha, glow = slot.scale * (0.3 + 0.7 * math.min(out, 1.1)), self.radius * out, slot.alpha * t, slot.glowAlpha
        if self.closing then
            if index == self.usedIndex then
                -- The used item pops: it swells and burns bright as it fades.
                scale = slot.scale * (1 + 0.7 * closeEase)
                glow = 1
                alpha = 1 - closeEase
            else
                distance = distance * (1 - 0.6 * closeEase)
                scale = scale * (1 - 0.5 * closeEase)
                alpha = alpha * (1 - closeEase)
            end
        end
        self:PlaceSlot(slot, scale, distance, slot.angle + SWIRL * (1 - out))
        slot:SetAlpha(math.max(0, alpha))
        slot.glow:SetAlpha(glow)
    end
end

-- Called from the secure snippet (CallMethod) on the key press and release.
function Rings:OpenRing()
    if not self.active then return end
    local ring = self.ring
    self.originX, self.originY = CursorInUIParent()
    ring:ClearAllPoints()
    ring:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.originX, self.originY)
    self.selected = false
    self.closing = false
    self.clock, self.openEase, self.labelFade = 0, 0, 0
    self.pointerAngle, self.pointerAlpha = 90, 0
    for _, slot in ipairs(self.slots) do
        slot.scale, slot.alpha, slot.glowAlpha = IDLE_SCALE, IDLE_ALPHA, 0
    end

    if #self.shownItems == 0 then
        self.radius = MIN_RADIUS
        self:Select(nil)
        ring.label:SetText("No quest items")
        ring.label:SetTextColor(0.6, 0.6, 0.6)
    else
        self:RefreshSlotStates()
        self:Select(1)
    end
    self:OnRingUpdate(0)
    ring:Show()
end

function Rings:CancelRing()
    if not self.ring:IsShown() or self.closing then return end
    self.closing = true
    self.closeTime = 0
    self.usedIndex = nil
    PlaySoundKit("IG_MAINMENU_CLOSE")
end

function Rings:CloseRing()
    if not self.ring:IsShown() or self.closing then return end
    self.closing = true
    self.closeTime = 0
    self.usedIndex = #self.shownItems > 0 and self.selected or nil
    if self.usedIndex then PlaySoundKit("IG_MAINMENU_OPTION") end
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
    -- Press and hold: the press does nothing (its "type" stays empty and the snippet stops it),
    -- the release runs "typerelease", set by the snippet to the runner macro.
    button:SetAttribute("pressAndHoldAction", 1)
    button:SetAttribute("count", 0)

    -- The runner: pressed as a key down by "/click BOLTRingRunner sN 1", it uses slot N's action
    -- from its "type-sN", "item-sN", ... attributes (written by SetSlotAction).
    -- No parent and never hidden, like OPie's: hiding the UI (Alt+Z) can't stop it, and having no
    -- size it never takes the mouse.
    local runner = CreateFrame("Button", RUNNER_NAME, nil, "SecureActionButtonTemplate")
    runner:SetAttribute("pressAndHoldAction", 1)
    runner:RegisterForClicks("AnyDown", "AnyUp")
    runner:EnableMouse(false)
    self.runner = runner
    button.OpenRing = function() self:OpenRing() end
    button.CloseRing = function() self:CloseRing() end

    button.CancelRing = function() self:CancelRing() end

    -- Shown (by the snippet) only while the key is held: catches the right-click that dismisses
    -- the ring, over the world and over other frames alike.
    local catcher = CreateFrame("Button", "BOLTRingCancelButton", UIParent, "SecureFrameTemplate")
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("FULLSCREEN_DIALOG")
    catcher:RegisterForClicks("RightButtonDown")
    catcher:SetScript("OnClick", function() end)
    catcher:Hide()

    SecureHandlerSetFrameRef(button, "screen", screen)
    SecureHandlerSetFrameRef(button, "catcher", catcher)
    SecureHandlerExecute(button, [[
        screen = self:GetFrameRef("screen")
        catcher = self:GetFrameRef("catcher")
        ringButton = self
    ]])
    SecureHandlerWrapScript(button, "OnClick", button, CLICK_SNIPPET)
    SecureHandlerWrapScript(catcher, "OnClick", button, CANCEL_SNIPPET)
    self.button = button
end

local function SameList(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

-- A slot's action is a table of secure action attributes, as on any SecureActionButton:
-- { type = "item", item = "item:123" }, { type = "spell", spell = 1234 },
-- { type = "macro", macrotext = "/say hi" }. Unknown keys are ignored.
local ACTION_KEYS = { "type", "item", "spell", "macro", "macrotext", "unit",
    "checkselfcast", "checkfocuscast", "checkmouseovercast" }

-- Items the way a bag click (and OPie) uses them: by item ID, your target when it fits, self
-- cast and focus cast modifiers honoured, nothing forced.
local function ItemAction(itemID)
    return { type = "item", item = "item:" .. itemID, checkselfcast = true, checkfocuscast = true }
end

-- Writes slot N's action on the runner as "*key-sN" (any modifiers, button "sN"). Out of combat.
function Rings:SetSlotAction(index, action)
    local suffix = "-s" .. index
    for _, key in ipairs(ACTION_KEYS) do
        self.runner:SetAttribute("*" .. key .. suffix, action and action[key] or nil)
    end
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

    for index = 1, MAX_SLOTS do
        self:SetSlotAction(index, items[index] and ItemAction(items[index]) or nil)
    end
    self.button:SetAttribute("count", #items)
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
