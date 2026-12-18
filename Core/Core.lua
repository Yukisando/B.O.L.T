-- B.O.L.T Core Framework (Brittle and Occasionally Lethal Tweaks)
-- Addon object, module registry and startup.
local ADDON_NAME, BOLT = ...

BOLT.name = ADDON_NAME
BOLT.version = "dev" -- replaced from the TOC metadata at startup
BOLT.modules = {}
BOLT.moduleOrder = {}

-- WoW: Forever runs on the modern (Mainline) client with interface 16xxx. Some
-- retail-only functions still exist there as stubs (the delve checks report a
-- delve in progress), so features are gated on the client, not only on the API.
-- Only the interface number decides: Retail 12.1.7 also has
-- C_GameRules.GetForeverExperiencePreset, so testing for that API made Retail
-- pass as Forever and silently turned off every Retail-only feature.
local interfaceVersion = select(4, GetBuildInfo()) or 0
BOLT.isForever = interfaceVersion >= 16000 and interfaceVersion < 20000

-- Systems a feature needs; checked once at load.
BOLT.has = {
    delves = not BOLT.isForever and C_PartyInfo ~= nil and C_PartyInfo.IsDelveInProgress ~= nil,
    specializations = not BOLT.isForever and GetSpecialization ~= nil and GetLootSpecialization ~= nil,
    toys = C_ToyBox ~= nil and C_ToyBox.GetToyInfo ~= nil and PlayerHasToy ~= nil,
    mountJournal = C_MountJournal ~= nil and C_MountJournal.GetMountFromSpell ~= nil,
    countdown = C_PartyInfo ~= nil and C_PartyInfo.DoCountdown ~= nil,
    transmogOutfits = C_TransmogOutfitInfo ~= nil and C_TransmogOutfitInfo.SetPendingTransmog ~= nil,
}

-- Per-character options. Module enabled states live account-wide in BOLTDB.moduleStates.
BOLT.defaults = {
    profile = {
        debug = false,
        unitFrames = {
            player = true,
            target = true,
            targetOfTarget = true,
            pet = true,
            party = true,
            castBars = true,
        },
        -- Player Frame, Target Frame and Personal Resource Display: hide and show conditions.
        -- Edited from each frame's Edit Mode dialog (B.O.L.T block) or the settings page.
        frameVisibility = {
            -- target / showWithTarget: "OFF", "ANY", "HOSTILE" (attackable) or "FRIENDLY" (not attackable)
            player = { hide = false, combat = false, target = "OFF", hover = false },
            target = { hide = false, combat = false, target = "OFF", hover = false },
            display = {
                showWithTarget = "OFF", -- also show with this kind of target (Edit Mode "In combat")
                idleAlpha = 0,          -- percent opacity out of combat; 0 keeps Blizzard's hiding
                rightClickMenus = false, -- right-click it for your menu, Shift + right-click for the target's
                petHealth = true,        -- half-height pet health bar on top of its health bar
                petHappiness = true,     -- thin mood line above the pet health bar (hunter pets)
                petFeed = true,          -- click the pet bar to feed (cheapest food it eats), pulse while hungry
                petDamage = true,        -- pets' share of your damage, shown briefly after combat
                ammoCount = true,        -- arrows/bullets left, shown briefly after each shot
                targetBar = true,        -- target health bar under its power bar (left two thirds)
                targetOfTargetBar = true, -- target of target on the same row (right third)
                totems = true,           -- hawk / totem timers as round nodes above the pet bar
            },
        },
        autoHide = {
            -- Fade groups: what brings each group back (any one is enough): hover (any member),
            -- combat, target (OFF, ANY, HOSTILE, FRIENDLY), group (in a party or raid), instance
            -- (dungeon, raid, arena, battleground). mounted: while mounted or on a flight path only
            -- hover and combat count. alpha: percent opacity while faded.
            groups = {
                g1 = { hover = true, combat = true, target = "ANY", group = false, instance = false, mounted = true, alpha = 0 },
                g2 = { hover = true, combat = false, target = "OFF", group = false, instance = false, mounted = true, alpha = 0 },
                g3 = { hover = true, combat = true, target = "OFF", group = false, instance = false, mounted = true, alpha = 0 },
                g4 = { hover = false, combat = true, target = "OFF", group = false, instance = false, mounted = true, alpha = 0 },
            },
            -- The fade group of each element (AutoHide.ELEMENTS), or "none" to never fade it.
            members = {
                mainBar = "g1", microMenu = "g1", bags = "g1",
                bar2 = "g1", bar3 = "g1", bar4 = "g1", bar5 = "g1", bar6 = "g1", bar7 = "g1", bar8 = "g1",
                stanceBar = "g1", petBar = "g1", xpBar = "g1", minimapButtons = "g1",
                buffs = "none", debuffs = "none", playerFrame = "none", petFrame = "none",
                focusFrame = "none", partyFrames = "none", questTracker = "none", minimap = "none",
            },
        },
        gameMenu = {
            showLeaveGroup = true,
            showReloadButton = true,
            groupToolsEnabled = true,
            raidMarkerIndex = 1, -- 1=Star ... 8=Skull, 0 = none
            showBattleTextToggles = true,
            showVolumeButton = true,
            showLootSpecButton = true,
        },
        playground = {
            showFavoriteToy = true,
            closeGameMenuOnCast = false,
            copyTargetMount = true,
        },
        mailBook = {
            openBags = true, -- open the bags on the Send Mail tab
        },
        wandShoot = {
            petAssist = true, -- old on/off; petMode ("assist", "defensive", "none") replaces it once picked
        },
        rings = {
            sounds = true, -- a soft tick when the aim moves to another item, a click when you use one
        },
        myDamage = {
            hideBlizzard = true, -- hide Blizzard's damage meter window while the panel is on
            group = false,       -- left-click: your spells (false) or the whole group (true)
            overall = false,     -- right-click: this fight (false) or the overall session (true)
        },
        skyriding = {
            enablePitchControl = true,
            invertPitch = true,
            requireMouseButton = true,
        },
        chat = {
            clean = true,       -- no borders, tab backgrounds or scroll bar; tabs on hover
            hoverOnly = true,   -- the text shows only on hover or while typing
            hideButtons = true, -- menu, channels, voice and social buttons
            history = true,     -- last lines of each tab come back after a reload or login
            copyMenu = true,    -- "Copy chat" in a tab's right-click menu
            inputTop = false,   -- input box above the window instead of below
            lineSpacing = 2,    -- pixels between chat lines, for readability
            hideBnetToasts = true, -- no Battle.net popups (friend online/offline, broadcasts, requests)
        },
        chatNotifier = {
            channels = {},
            soundID = 8959,
        },
        chatPopups = {
            clickThrough = true, -- the mouse goes through the popups to the world
            historyTab = true,   -- a "Popups" chat tab keeps every popup to read again
            channels = { WHISPER = true, BN_WHISPER = true, PARTY = true, PARTY_LEADER = true, GUILD = true },
            -- thin one-line info popups in the same box
            info = { skill = true, pet = true, level = true, money = true, rep = true, xp = true, spell = true, friend = true },
        },
        soundMuter = {
            mutedSoundIDs = {},
        },
        -- How far Edit Mode lets a frame go: BLIZZARD (whole frame on screen), MAP (only the
        -- visible map, the empty space around it may leave the screen), FREE (anywhere).
        -- Set from the Minimap's Edit Mode dialog.
        screenEdges = {
            minimapEdge = "MAP",
            chatEdge = "TEXT",   -- chat window: BLIZZARD, TEXT (text and input box on screen) or FREE
        },
        minimap = {
            buttons = "BOTTOM", -- side of the map for the button bar: TOP, BOTTOM, LEFT or RIGHT
            wheelZoom = true,
            zoom = 0, -- the zoom you last picked, put back after loading screens
            showFPS = false,  -- faded FPS next to the clock
            showSpeed = true, -- movement speed in the map's bottom-left corner
        },
        nameplatesEnhancement = {
            manaUsers = true,
            manaColor = { r = 0.2, g = 0.4, b = 1.0 },
            instanceOnly = false,
            targetEmphasis = true,
            friendlyTarget = true, -- friendly plates only for the friend you target
            interruptCue = true,
            rangeHint = true,
            interruptColor = { r = 0.3, g = 1.0, b = 0.45 },
            dotOverlay = true, -- WoW: Forever only
            dotWaitFirstTick = true, -- a DoT counts once its first tick has landed
            dotColor = { r = 0.85, g = 0.55, b = 1.0 },
            dotKillColor = { r = 1.0, g = 0.82, b = 0.0 },
        },
        rangedTimer = {
            attach = true, -- sit under the Personal Resource Display when it is on
        },
        keyShare = {
            rouletteEnabled = true,
        },
        zoneQuests = {
            manual = {}, -- quest IDs you tracked by hand: they stay tracked in every zone
        },
        roleplay = {
            -- -1 = disabled; otherwise a 1-based index into C_EditMode.GetLayouts().layouts
            editModeProfileIndex = -1,
            editModeOOCProfileIndex = -1,
            toggleTrpToolbar = false,
            autoThankBuffs = true,
        },
    },
}

-- Modules with an on/off toggle and their state on a fresh install. Existing players keep
-- what they saved.
BOLT.defaultModuleStates = {
    cooldownFont = true,
    gameMenu = true,
    unitFrames = true,
    tooltip = true,
    rangedTimer = true,
    autoHide = false,
    minimap = true,
    playground = false,
    skyriding = false,
    wandShoot = false,
    rings = true,
    doubleClickFishing = false,
    wowheadLink = true,
    cameraZoom = true,
    cheetahWarning = true,
    myDamage = true,
    autoRepSwitch = false,
    autoSell = false,
    mailBook = true,
    campfire = false,
    smartTeleport = false,
    chatNotifier = false,
    chatPopups = true,
    autoPartyChat = false,
    achievementTracker = false,
    savedInstances = false,
    soundMuter = false,
    nameplatesEnhancement = true,
    partyFramesCenterGrowth = true,
    partyClassColors = true,
    keyShare = true,
    zoneQuests = true, -- WoW: Forever
    questChains = true, -- WoW: Forever
    questItems = true, -- WoW: Forever
}

-- Modules that also get an on/off checkbox in the minimap tracking menu.
BOLT.trackingMenuModules = {
    rangedTimer = true,
    autoHide = true,
    gameMenu = true,
    autoSell = true,
    mailBook = true,
    campfire = true,
    autoRepSwitch = true,
    skyriding = true,
    chatNotifier = true,
    chatPopups = true,
    keyShare = true,
    achievementTracker = true,
    zoneQuests = true,
}

---------------------------------------------------------------------------
-- Module registry
---------------------------------------------------------------------------

-- Modules may define:
--   displayName       label used in menus and chat
--   alwaysOn          enabled on every login, no user toggle (Config, Admin, ...)
--   IsSupported()     return false to skip the module on this client (e.g. Forever)
--   OnInitialize()    runs once, before the first OnEnable
--   OnEnable() / OnDisable()
function BOLT:RegisterModule(name, module)
    if self.modules[name] then return end
    if module.IsSupported and not module:IsSupported() then return end

    module.name = name
    module.parent = self
    self.modules[name] = module
    table.insert(self.moduleOrder, name)
end

-- Writes a setting and lets everything that shows it catch up: the owning module (first path
-- key) gets OnSettingChanged(lastKey), and the settings page refreshes. Used by the settings
-- page and by the Edit Mode dialogs, so both always show the same value.
function BOLT:SetSetting(path, value)
    self:SetConfig(value, unpack(path))
    local mod = self.modules[path[1]]
    if mod and (mod.active or mod.alwaysOn) and mod.OnSettingChanged then
        mod:OnSettingChanged(path[#path], path)
    end
    local config = self.modules.config
    if config and config.pages and mod ~= config then
        config:RefreshAll()
    end
end

function BOLT:GetModule(name)
    return self.modules[name]
end

function BOLT:IsModuleEnabled(name)
    local mod = self.modules[name]
    if mod and mod.alwaysOn then return true end
    if not (self.db and BOLTDB) then return false end
    if self.LAYOUT_MODULES[name] then
        return self:GetLayout().modules[name] == true
    end
    return BOLTDB.moduleStates ~= nil and BOLTDB.moduleStates[name] == true
end

function BOLT:InitializeModule(mod)
    if mod._initialized then return end
    mod._initialized = true
    if mod.OnInitialize then mod:OnInitialize() end
end

function BOLT:ActivateModule(mod)
    self:InitializeModule(mod)
    if mod.active then return end
    mod.active = true
    if mod.OnEnable then mod:OnEnable() end
end

function BOLT:DeactivateModule(mod)
    if not mod.active then return end
    mod.active = false
    if mod.OnDisable then mod:OnDisable() end
end

-- Enable or disable a toggleable module immediately and persist the choice: in the current
-- Edit Mode layout for UI modules, account-wide for the rest.
function BOLT:SetModuleEnabled(name, enabled)
    enabled = enabled and true or false
    if self.LAYOUT_MODULES[name] then
        self:GetLayout().modules[name] = enabled
    else
        BOLTDB.moduleStates[name] = enabled
    end

    local mod = self.modules[name]
    if not mod then
        self:Print(("Module '%s' is not available on this client."):format(tostring(name)))
        return
    end

    if enabled then
        self:ActivateModule(mod)
    else
        self:DeactivateModule(mod)
    end
    -- Toggles also come from the tracking menu and slash commands: keep the settings page in step.
    local config = self.modules.config
    if config and config.pages then
        config:RefreshAll()
    end
    self:Print(("%s %s."):format(mod.displayName or name, enabled and "enabled" or "disabled"))
end

-- Toggleable modules in registration order, for menus and status output.
function BOLT:GetToggleableModules()
    local list = {}
    for _, name in ipairs(self.moduleOrder) do
        local mod = self.modules[name]
        if not mod.alwaysOn and self.defaultModuleStates[name] ~= nil then
            table.insert(list, mod)
        end
    end
    return list
end

---------------------------------------------------------------------------
-- Output
---------------------------------------------------------------------------

function BOLT:Print(msg)
    print("|cff00aaff[B.O.L.T]|r " .. tostring(msg))
end

function BOLT:Debug(msg)
    if self.db and self.db.profile.debug then
        self:Print("|cffff0000[DEBUG]|r " .. tostring(msg))
    end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------

-- Inject module toggles into the minimap tracking dropdown.
function BOLT:HookMinimapTrackingMenu()
    if not (Menu and Menu.ModifyMenu) then return end

    Menu.ModifyMenu("MENU_MINIMAP_TRACKING", function(_, rootDescription)
        rootDescription:CreateDivider()
        rootDescription:CreateTitle("|cff00aaffB.O.L.T|r")
        for _, mod in ipairs(self:GetToggleableModules()) do
            local name = mod.name
            if self.trackingMenuModules[name] then
                rootDescription:CreateCheckbox(mod.displayName or name,
                    function() return self:IsModuleEnabled(name) end,
                    function() self:SetModuleEnabled(name, not self:IsModuleEnabled(name)) end)
            end
        end
    end)
end

function BOLT:OnLogin()
    self.version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "dev"
    if self.version:find("@", 1, true) then
        self.version = "dev"
    end

    self:InitializeDatabase()
    self:HookMinimapTrackingMenu()
    -- Blizzard may already have reported the active Edit Mode layout.
    local lem = self.LibEditMode
    local layoutName = lem and lem:GetActiveLayoutName()
    if layoutName then
        self:GetLayout(layoutName)
        self.layoutName = layoutName
        self.db.profile.lastLayout = layoutName
    end

    local enabled = {}
    for _, name in ipairs(self.moduleOrder) do
        local mod = self.modules[name]
        if self:IsModuleEnabled(name) then
            self:ActivateModule(mod)
            if not mod.alwaysOn then
                table.insert(enabled, mod.displayName or name)
            end
        end
    end

    self:Print(("v%s loaded. Enabled: %s"):format(self.version,
        #enabled > 0 and table.concat(enabled, ", ") or "(none)"))
end

-- Modules are started from a timer instead of PLAYER_LOGIN/ADDON_LOADED handlers:
-- running addon code while Blizzard builds the secure UI (GameMenuFrame_Setup in
-- particular) taints the game menu button callbacks and causes ADDON_ACTION_FORBIDDEN
-- on Logout/Exit. Waiting until the player is in the world and out of combat avoids it.
local function TryStart()
    if BOLT._started then return end
    if not (IsLoggedIn() and GameMenuFrame) or InCombatLockdown() then
        C_Timer.After(0.2, TryStart)
        return
    end
    BOLT._started = true
    BOLT:OnLogin()
end

C_Timer.After(0, TryStart)

_G[ADDON_NAME] = BOLT
