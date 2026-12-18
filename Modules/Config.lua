-- B.O.L.T Configuration UI
-- Settings pages are built from the declarative PAGES table below. Each section
-- belongs to a module; sections for modules missing on this client (e.g. WoW:
-- Forever) are skipped, and a disabled module's options collapse.

local ADDON_NAME, BOLT = ...

local Config = {
    displayName = "Settings",
    alwaysOn = true,
}

local ROW_HEIGHT = 30
local OPTION_X = 50
local SECTION_HEADER = 54

---------------------------------------------------------------------------
-- Setting helpers
---------------------------------------------------------------------------

local function GetSetting(path)
    return BOLT:GetConfig(unpack(path))
end

-- Writes a setting and lets the owning module react (module name = first path key). Shared with
-- the Edit Mode dialogs (BOLT:SetSetting), so both always show the same value.
local function SetSetting(path, value)
    BOLT:SetSetting(path, value)
end

local function Module(name)
    return BOLT.modules[name]
end

---------------------------------------------------------------------------
-- Page definitions
---------------------------------------------------------------------------

local MARKER_NAMES = { "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }

local function LayoutOptions(settingKey)
    return function()
        local options = { { value = -1, label = "Disabled" } }
        local roleplay = Module("roleplay")
        for index, layout in ipairs(roleplay:GetCustomLayouts()) do
            table.insert(options, { value = index, label = layout.layoutName or ("Layout " .. index) })
        end
        return options
    end
end

-- A multi-select dropdown over a section's on/off settings: entries = { { key, label }, ... }.
local function ToggleList(section, label, allText, entries)
    return {
        type = "multiselect", label = label, width = 300, allText = allText,
        isSelected = function(key) return GetSetting({ section, key }) and true or false end,
        toggle = function(key, selected) SetSetting({ section, key }, selected) end,
        options = function()
            local list = {}
            for _, entry in ipairs(entries) do
                table.insert(list, { value = entry[1], label = entry[2] })
            end
            return list
        end,
    }
end

-- Auto-hide fade groups: for each group, the frames in it and what brings it back, then its
-- opacity. Picking a frame for a group takes it out of the group it was in. The target kinds in
-- the conditions list act as one choice: picking one replaces the other.
local TARGET_ENTRIES = {
    { value = "target:ANY", label = "Any target", kind = "ANY" },
    { value = "target:HOSTILE", label = "Attackable target", kind = "HOSTILE" },
    { value = "target:FRIENDLY", label = "Not attackable target", kind = "FRIENDLY" },
}

local function TargetEntry(value)
    for _, entry in ipairs(TARGET_ENTRIES) do
        if entry.value == value then return entry end
    end
end

local function AutoHideGroup(options, autoHide, id)
    local function Path(field) return { "autoHide", "groups", id, field } end
    local function Value(field) return autoHide.RuleValue(autoHide.Rule(id), field) end

    table.insert(options, { type = "header", label = autoHide.GroupName(id) })
    table.insert(options, {
        type = "multiselect", label = "Frames:", width = 330,
        options = function()
            local list = {}
            for _, element in ipairs(autoHide.ELEMENTS) do
                table.insert(list, { value = element.key, label = element.label })
            end
            return list
        end,
        isSelected = function(key) return autoHide.MemberOf(key) == id end,
        toggle = function(key, selected) autoHide.SetMember(key, selected and id or autoHide.NONE) end,
    })
    table.insert(options, {
        type = "multiselect", label = "Shows on:", width = 230,
        options = function()
            local list = {}
            for _, condition in ipairs(autoHide.CONDITIONS) do
                table.insert(list, { value = condition.key, label = condition.label })
            end
            for _, entry in ipairs(TARGET_ENTRIES) do
                table.insert(list, { value = entry.value, label = entry.label })
            end
            table.insert(list, { value = "mounted", label = "Not while mounted (hover and combat still count)" })
            return list
        end,
        isSelected = function(value)
            local entry = TargetEntry(value)
            if entry then return Value("target") == entry.kind end
            return Value(value) and true or false
        end,
        toggle = function(value, selected)
            local entry = TargetEntry(value)
            if entry then
                SetSetting(Path("target"), selected and entry.kind or "OFF")
            else
                SetSetting(Path(value), selected)
            end
        end,
    })
    table.insert(options, {
        type = "slider", label = "Faded:", width = 110, sameRow = true,
        path = Path("alpha"), min = 0, max = 100, step = 5,
        format = function(value) return ("%d%%"):format(value) end,
    })
end

local function AutoHideOptions()
    local autoHide = Module("autoHide")
    if not autoHide then return {} end
    local options = {}
    for _, id in ipairs(autoHide.GROUP_IDS) do
        AutoHideGroup(options, autoHide, id)
    end
    return options
end

local BUTTON_SIDES = {
    { value = "TOP", label = "Top, under the title" },
    { value = "BOTTOM", label = "Bottom" },
    { value = "LEFT", label = "Left column" },
    { value = "RIGHT", label = "Right column" },
}

-- Opens Blizzard's Edit Mode from the settings page.
local function OpenEditMode()
    if InCombatLockdown() then
        BOLT:Print("Edit Mode can't open in combat.")
        return
    end
    -- :Hide() rather than HideUIPanel, as in GameMenu:OpenSettingsFromMenu (taint).
    if SettingsPanel and SettingsPanel:IsShown() then SettingsPanel:Hide() end
    if GameMenuFrame and GameMenuFrame:IsShown() then GameMenuFrame:Hide() end
    C_Timer.After(0.1, function()
        if EditModeManagerFrame and not InCombatLockdown() then ShowUIPanel(EditModeManagerFrame) end
    end)
end

local PAGES = {
    {
        -- Everything that changes how the game's UI looks.
        title = "Interface",
        sections = {
            {
                module = "cooldownFont",
                description = "The game's text in Cooldown Sans, ColdSnap's own rounded typeface made to be easy to read. Pick where: the interface, chat, nameplates, names above characters, damage numbers, the combat text above you. Other addons keep their own fonts. Names and damage numbers follow a change after logging out to the character list and back in.",
                options = {
                    { type = "multiselect", label = "Use it for:", width = 300, allText = "Everywhere",
                        isSelected = function(value) return Module("cooldownFont"):IsPartEnabled(value) end,
                        toggle = function(value, selected) Module("cooldownFont"):SetPartEnabled(value, selected) end,
                        options = function()
                            local list = {}
                            for _, part in ipairs(Module("cooldownFont").PARTS) do
                                table.insert(list, { value = part.key, label = part.label })
                            end
                            return list
                        end },
                },
            },
            {
                module = "unitFrames",
                title = "Unit Frames & Cast Bars",
                description = "Restyles the game UI with Blizzard's own art. Unit frames lose their round portrait: the frame stretches over its space and the bars widen. Cast bars show the spell name on the bar. Turning something off takes a /reload.",
                editMode = "select the Player, Target, Focus, Pet or Party frame or the Cast Bar and tick its Flat style option.",
                options = {
                    ToggleList("unitFrames", "Restyle:", "Everything", {
                        { "player", "Player" },
                        { "target", "Target and focus" },
                        { "targetOfTarget", "Target of target" },
                        { "pet", "Pet" },
                        { "party", "Party" },
                        { "castBars", "Cast bars" },
                    }),
                },
            },
            {
                module = "minimap",
                description = "A square minimap framed with Blizzard's own art. The zone name and clock sit in a title bar above it, and the minimap buttons (tracking, calendar, mail, expansion summary, instance difficulty, addon list and a drawer for addon buttons) in one bar. Drag an addon button from the drawer onto the bar to pin it at the far end; drag it off to put it back. Coordinates sit inside the map, with your movement speed in the opposite corner, and the FPS can show next to the clock. Turning it off takes a /reload.",
                editMode = "select the Minimap to pick where its buttons go and turn wheel zoom, the FPS and the speed on or off.",
                options = {
                    { type = "dropdown", label = "Minimap buttons:", width = 170, path = { "minimap", "buttons" },
                        options = function() return BUTTON_SIDES end },
                    { type = "checkbox", label = "Zoom with the mouse wheel (hides the +/- buttons, zooms back out after 20 seconds)", path = { "minimap", "wheelZoom" } },
                    { type = "checkbox", label = "FPS next to the clock", path = { "minimap", "showFPS" } },
                    { type = "checkbox", label = "Movement speed in the bottom-left corner", path = { "minimap", "showSpeed" } },
                },
            },
            {
                module = "frameVisibility",
                description = "Hide the Player and Target frames and pick when they come back. Pair a hidden Player Frame with Blizzard's Personal Resource Display (your health and power under your character), which B.O.L.T can also fade out of combat, make right-clickable and top with your pet's health.",
                editMode = "select the Player Frame, the Target Frame or the Personal Resource Display.",
            },
            {
                module = "tooltip",
                description = "Tooltips get a see-through black background instead of Blizzard's dark blue, and unit tooltips lose the health bar underneath.",
            },
            {
                module = "rangedTimer",
                description = (BOLT.isForever
                    and "Fills between your auto attacks (main hand, off hand and ranged, read from the game's own swing timer, which it replaces)"
                    or "A bar that fills between your Auto Shots")
                    .. ", so you can fit casts and moves between them. A faint sweep across the Personal Resource Display's health bar (the off hand across its power bar), or bars that float on their own when that display is off.",
                editMode = "select Swing Timer to attach it or let it float, move it and set its width.",
                options = {
                    { type = "checkbox", label = "Show it on the Personal Resource Display's bars when that display is on", path = { "rangedTimer", "attach" } },
                },
            },
            {
                module = "nameplatesEnhancement",
                description = "Small fixes on top of Blizzard's nameplates.",
                options = {
                    { type = "checkbox", label = "Color enemy mana users (healers and casters)", path = { "nameplatesEnhancement", "manaUsers" } },
                    { type = "color", label = "Color:", path = { "nameplatesEnhancement", "manaColor" }, indent = 24,
                        default = { r = 0.2, g = 0.4, b = 1.0 }, requires = { "nameplatesEnhancement", "manaUsers" } },
                    { type = "checkbox", label = "Only in instances (dungeons, raids, scenarios)", path = { "nameplatesEnhancement", "instanceOnly" },
                        indent = 24, requires = { "nameplatesEnhancement", "manaUsers" } },
                    { type = "checkbox", label = "Larger nameplate for your target, the others slightly faded", path = { "nameplatesEnhancement", "targetEmphasis" } },
                    { type = "checkbox", label = "Show a friend's nameplate (with health) only while you target them; other friendly nameplates stay hidden (not in instances)", path = { "nameplatesEnhancement", "friendlyTarget" } },
                    { type = "checkbox", label = "Outline enemy casts you can interrupt right now (interruptible, and your interrupt is ready)", path = { "nameplatesEnhancement", "interruptCue" } },
                    { type = "color", label = "Color:", path = { "nameplatesEnhancement", "interruptColor" }, indent = 24,
                        default = { r = 0.3, g = 1.0, b = 0.45 }, requires = { "nameplatesEnhancement", "interruptCue" } },
                    { type = "checkbox", label = "Range dot on enemy nameplates: dark red when out of your reach (measured with your interrupt or a basic attack), yellow when too close to shoot (hunters), none when in reach", path = { "nameplatesEnhancement", "rangeHint" } },
                    { type = "checkbox", label = "DoT overlay: a striped shield over the health your DoTs (and your pet's) will still take; if it covers it all, they'll kill", path = { "nameplatesEnhancement", "dotOverlay" },
                        available = function() return BOLT.isForever end },
                    { type = "checkbox", label = "Count a DoT only once its first tick has landed", path = { "nameplatesEnhancement", "dotWaitFirstTick" },
                        indent = 24, requires = { "nameplatesEnhancement", "dotOverlay" }, available = function() return BOLT.isForever end },
                    { type = "color", label = "Color:", path = { "nameplatesEnhancement", "dotColor" }, indent = 24,
                        default = { r = 0.85, g = 0.55, b = 1.0 }, requires = { "nameplatesEnhancement", "dotOverlay" },
                        available = function() return BOLT.isForever end },
                    { type = "color", label = "When they will kill it:", path = { "nameplatesEnhancement", "dotKillColor" }, indent = 24,
                        default = { r = 1.0, g = 0.82, b = 0.0 }, requires = { "nameplatesEnhancement", "dotOverlay" },
                        available = function() return BOLT.isForever end },
                },
            },
            {
                module = "autoHide",
                description = "Hides parts of the UI until you need them, in fade groups. Put frames in a group, then tick what brings the group back: mouse over, combat, a target, being in a group or in an instance. Any one is enough; tick nothing and the group stays faded. A group fades in and out as one: hovering any of its frames shows them all. Everything shows in Edit Mode; a group with an action bar also shows while you drag a spell or item.",
                editMode = "select any of these frames and pick its group under \"Fades with\"; the group's conditions are listed under it.",
                keepOptions = true, -- the group editor stays here, under the Edit Mode button
                options = AutoHideOptions,
            },
            {
                module = "partyFramesCenterGrowth",
                description = "Keeps raid-style party frames centered as members join or leave. Requires Raid-Style Party Frames in Edit Mode.",
            },
            {
                module = "partyClassColors",
                description = "Party members' names take their class colour, so you can tell classes apart at a glance (a warrior's name is brown, a mage's light blue). Works on both party frame styles.",
            },
        },
    },
    {
        title = "Quality of Life",
        sections = {
            {
                module = "gameMenu",
                options = {
                    { type = "checkbox", label = "Show Leave Group button", path = { "gameMenu", "showLeaveGroup" } },
                    { type = "checkbox", label = "Show Reload UI button", path = { "gameMenu", "showReloadButton" } },
                    { type = "checkbox", label = BOLT.has.countdown and "Show group tools (ready check, countdown, raid marker)" or "Show group tools (ready check, raid marker)", path = { "gameMenu", "groupToolsEnabled" } },
                    { type = "markers", label = "Raid marker:", path = { "gameMenu", "raidMarkerIndex" }, requires = { "gameMenu", "groupToolsEnabled" } },
                    { type = "checkbox", label = "Show damage/healing number toggles", path = { "gameMenu", "showBattleTextToggles" } },
                    { type = "checkbox", label = "Show volume button", path = { "gameMenu", "showVolumeButton" } },
                    { type = "checkbox", label = "Show loot specialization button", path = { "gameMenu", "showLootSpecButton" },
                        available = function() return BOLT.has.specializations end },
                },
            },
            {
                module = "autoSell",
                description = "Sells every junk (grey) item and everything on your sell list when you open a merchant. Alt + right-click an item in your bags to add it to the sell list or take it off; listed items show a coin on their bag slot. The list is shared by all your characters.",
                options = {
                    { type = "button", label = "Clear Sell List", width = 140,
                        onClick = function() Module("autoSell"):ClearList() end },
                },
            },
            {
                module = "mailBook",
                description = "At a mailbox, opens your bags and lists the last 5 characters you sent mail to beside the Send Mail tab: click a name to put it in the To field, right-click to take it off. The list is shared by all your characters.",
                options = {
                    { type = "checkbox", label = "Open my bags on the Send Mail tab", path = { "mailBook", "openBags" } },
                    { type = "button", label = "Clear Recent List", width = 140,
                        onClick = function() Module("mailBook"):ClearList() end },
                },
            },
            {
                module = "campfire",
                description = "While you're near a campfire, a small panel in the My Damage style lists the camp benefits resting there gives you, with the warm-up countdown while you sit and the time left once you have them. Click-through, and hidden in combat.",
                editMode = "select Camp to move it and set its width and opacity.",
            },
            {
                module = "cameraZoom",
                description = "Lets the camera zoom out as far as the game allows, past the limit of Blizzard's own slider. Turning it off puts the game's default back.",
            },
            {
                module = "autoRepSwitch",
                description = "Switches the watched reputation bar to the faction you just gained reputation with.",
            },
            {
                module = "smartTeleport",
                description = "Shows teleports you own that fit the zone you're viewing, below the World Map.",
            },
            {
                module = "savedInstances",
                description = "Lists current-expansion dungeons and raids and your lockouts. /boltsaved or middle-click the game menu gear.",
            },
        },
    },
    {
        title = "Quests",
        sections = {
            {
                module = "zoneQuests",
                description = "The objective tracker follows you: it shows the quests you can work on in the zone you're in (their mobs, objects or items are here, or a finished quest's turn-in is) and drops the others as you travel. A quest you track by hand stays tracked everywhere until you untrack it; one you untrack stays off until you change zone.",
                warning = function()
                    local missing = BOLT.QuestData:MissingText()
                    return missing and (missing .. "\n|cff888888Until then, a quest counts when it's under this zone's name in your quest log.|r")
                end,
            },
            {
                module = "questChains",
                description = "A quest's tooltip says where it sits in its quest chain (\"Quest chain: step 2 of 6\"). Hold Shift to see every step, the ones you've done ticked. Works in the quest log, the objective tracker and on quest links.",
                warning = function() return BOLT.QuestData:MissingText() end,
            },
            {
                module = "questItems",
                description = "Quest items in your bags say on their tooltip whether a quest in your log still needs them (\"Needed for: ...\") or they're safe to throw away. Also flags items that start a quest you haven't done, and quest items a quest you haven't picked up yet will want.",
                warning = function() return BOLT.QuestData:MissingText() end,
            },
        },
    },
    {
        title = "Gameplay",
        sections = {
            {
                module = "wandShoot",
                description = "One key to attack: it targets the enemy under the mouse (or keeps your current target), sends your pet to attack it and starts your wand's Shoot. Hunters start Auto Shot with their bow or gun, or a melee swing when the enemy is too close to shoot. Without a pet out it just attacks. Pressing it again doesn't stop the shooting. Works in combat.",
                options = {
                    { type = "keybind", label = "Attack key:", binding = "CLICK BOLTWandShootButton:LeftButton" },
                    { type = "dropdown", label = "Pet mode:", width = 230,
                        get = function() return Module("wandShoot"):GetPetMode() end,
                        set = function(value) Module("wandShoot"):SetPetMode(value) end,
                        options = function() return Module("wandShoot"):PetModeOptions() end },
                },
            },
            {
                module = "rings",
                description = "Hold the key and a ring of your usable quest items opens around the cursor, the super-tracked quest's item first (at the top). Move the mouse toward an item and let go of the key to use it; let go without moving to use the first one, or right-click to dismiss it. Works in combat; the ring's list catches up with new items once combat ends.",
                options = {
                    { type = "keybind", label = "Quest ring key:", binding = "CLICK BOLTQuestRingButton:LeftButton" },
                    { type = "checkbox", label = "Sounds while aiming and using", path = { "rings", "sounds" } },
                },
            },
            {
                module = "myDamage",
                description = "A small, quiet panel with only your damage: your rank in the group and your own spells and pets, best first, for the current fight (the last one once it ends). Left-click it to switch between your spells and the whole group, right-click to switch between this fight and the overall total. It reads Blizzard's damage meter, so that has to stay on in the game options; its window is hidden instead.",
                editMode = "select My Damage to move it, and set how many lines it lists, its width, its opacity, whether clicks go through it and whether Blizzard's meter window hides.",
                keepOptions = true,
                options = {
                    { type = "checkbox", label = "Hide Blizzard's damage meter window", path = { "myDamage", "hideBlizzard" } },
                },
            },
            {
                module = "cheetahWarning",
                description = "Hunters: a quiet gold hint and a soft chime when combat starts while Aspect of the Cheetah or of the Pack is on you, then a silent reminder every few seconds until you change aspect or combat ends.",
            },
            {
                module = "doubleClickFishing",
                description = "Double right-click on the world to cast Fishing while a fishing rod is equipped. It stays out of the way in combat, while mounted, with a character under the mouse, with loot open, and while your line is already in the water.",
            },
            {
                module = "skyriding",
                description = "While skyriding, strafe keys turn instead (and forward/back can pitch). Use /bolt reset if keys ever feel stuck.",
                options = {
                    { type = "checkbox", label = "Pitch control (forward/back keys)", path = { "skyriding", "enablePitchControl" } },
                    { type = "checkbox", label = "Invert pitch", path = { "skyriding", "invertPitch" }, requires = { "skyriding", "enablePitchControl" } },
                    { type = "checkbox", label = "Only while holding the left mouse button", path = { "skyriding", "requireMouseButton" } },
                },
            },
        },
    },
    {
        title = "Social",
        sections = {
            {
                module = "chat",
                description = "Blizzard's chat, made quiet: everything in one place for the chat window, the sound on new messages and the popups. With Chattynator turned on, the chat window is left alone (turn it off in the addon list to use this).",
                editMode = "select the chat window for its window options, the sound and popups switches, and its group under \"Fades with\" (it stays shown while you type); select Chat Popups to move the popups, size them and make them click-through.",
                keepOptions = true,
                options = {
                    { type = "header", label = "Chat window" },
                    { type = "checkbox", label = "Clean window: no borders, tab backgrounds or scroll bar; tabs and a soft background only while the mouse is over it", path = { "chat", "clean" } },
                    { type = "checkbox", label = "Show the messages only while the mouse is over the chat or you type", path = { "chat", "hoverOnly" },
                        indent = 24, requires = { "chat", "clean" } },
                    { type = "checkbox", label = "Hide the chat buttons (menu, channels, voice, social)", path = { "chat", "hideButtons" } },
                    { type = "checkbox", label = "Input box only while typing (Blizzard's \"IM style\")",
                        get = function() return (C_CVar and C_CVar.GetCVar or GetCVar)("chatStyle") == "im" end,
                        set = function(value) pcall(C_CVar and C_CVar.SetCVar or SetCVar, "chatStyle", value and "im" or "classic") end },
                    { type = "checkbox", label = "Input box on top (above the tabs) instead of below the window", path = { "chat", "inputTop" } },
                    { type = "slider", label = "Text size (every window):", width = 160, min = 8, max = 24, step = 1,
                        get = function() return Module("chat"):GetTextSize() end,
                        set = function(value) Module("chat"):SetTextSize(value) end },
                    { type = "slider", label = "Room between lines:", width = 160, path = { "chat", "lineSpacing" }, min = 0, max = 8, step = 1,
                        format = function(value) return ("%d px"):format(value) end },
                    { type = "checkbox", label = "Keep the last lines of each tab after a reload or login", path = { "chat", "history" } },
                    { type = "checkbox", label = "Hide Battle.net notifications (friend online or offline, broadcasts, friend requests)", path = { "chat", "hideBnetToasts" } },
                    { type = "checkbox", label = "\"Copy chat\" in a tab's right-click menu (also /copychat)", path = { "chat", "copyMenu" } },
                    { type = "button", label = "Copy chat", width = 120, onClick = function() Module("chat"):ShowCopy() end },
                    { type = "header", label = "Sound on new messages" },
                    { type = "checkbox", label = "Play a sound when a message arrives in the chats you pick",
                        get = function() return BOLT:IsModuleEnabled("chatNotifier") end,
                        set = function(value) BOLT:SetModuleEnabled("chatNotifier", value) end },
                    { type = "dropdown", label = "Sound:", width = 170, indent = 24,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatNotifier") end,
                        get = function() return Module("chatNotifier"):GetSoundID() end,
                        set = function(value)
                            Module("chatNotifier"):SetSoundID(value)
                            Module("chatNotifier"):PlayNotification()
                        end,
                        options = function()
                            local list = {}
                            for _, sound in ipairs(Module("chatNotifier").SOUND_OPTIONS) do
                                table.insert(list, { value = sound.soundID, label = sound.label })
                            end
                            return list
                        end },
                    { type = "button", label = "Preview", width = 70, sameRow = true,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatNotifier") end,
                        onClick = function() Module("chatNotifier"):PlayNotification() end },
                    { type = "multiselect", label = "Chats:", width = 300, indent = 24,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatNotifier") end,
                        isSelected = function(value) return Module("chatNotifier"):IsChannelEnabled(value) end,
                        toggle = function(value, selected) Module("chatNotifier"):SetChannelEnabled(value, selected) end,
                        options = function()
                            local list = {}
                            for _, channel in ipairs(Module("chatNotifier").CHANNEL_TYPES) do
                                table.insert(list, { value = channel.event, label = channel.label })
                            end
                            return list
                        end },
                    { type = "header", label = "Popups" },
                    { type = "checkbox", label = "Show new messages as small popups too",
                        get = function() return BOLT:IsModuleEnabled("chatPopups") end,
                        set = function(value) BOLT:SetModuleEnabled("chatPopups", value) end },
                    { type = "multiselect", label = "Chats:", width = 300, indent = 24,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatPopups") end,
                        isSelected = function(value) return Module("chatPopups"):IsChannelEnabled(value) end,
                        toggle = function(value, selected) Module("chatPopups"):SetChannelEnabled(value, selected) end,
                        options = function()
                            local list = {}
                            for _, channel in ipairs(Module("chatPopups").CHANNEL_TYPES) do
                                table.insert(list, { value = channel.event, label = channel.label })
                            end
                            return list
                        end },
                    { type = "checkbox", label = "Click-through: the mouse goes through the popups (off: hover keeps one up, left-click replies in that chat, right-click whispers the sender, or closes a whisper)",
                        path = { "chatPopups", "clickThrough" }, indent = 24,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatPopups") end },
                    { type = "checkbox", label = "History tab: a \"Popups\" chat tab keeps every popup, with the time, to read again later",
                        path = { "chatPopups", "historyTab" }, indent = 24,
                        enabledIf = function() return BOLT:IsModuleEnabled("chatPopups") end },
                    { type = "multiselect", label = "Info popups:", width = 300, indent = 24, allText = "All",
                        enabledIf = function() return BOLT:IsModuleEnabled("chatPopups") end,
                        isSelected = function(value) return Module("chatPopups"):IsInfoEnabled(value) end,
                        toggle = function(value, selected) Module("chatPopups"):SetInfoEnabled(value, selected) end,
                        options = function()
                            local list = {}
                            for _, info in ipairs(Module("chatPopups").INFO_TYPES) do
                                table.insert(list, { value = info.key, label = info.label })
                            end
                            return list
                        end },
                },
            },
            {
                module = "autoPartyChat",
                description = "When you join a group, the chat box switches to Party (Raid in a raid, Instance in a dungeon finder group), and back to Say when you leave. It switches even from a whisper or a channel, since that is often how you asked for the invite. Leaving only puts Say back if the box was still on the group.",
            },
            {
                module = "wowheadLink",
                description = "Hover an item, spell, NPC, quest or achievement and press the keybind (Ctrl+C by default) to get its Wowhead link.",
            },
            {
                module = "keyShare",
                description = "When someone types \"!keys\" in party, raid or guild chat, links your Mythic+ keystone there.",
                options = {
                    { type = "checkbox", label = "Roulette: pick a random key from everyone's answers and announce it", path = { "keyShare", "rouletteEnabled" } },
                },
            },
        },
    },
    {
        title = "Tracking",
        sections = {
            {
                module = "achievementTracker",
                description = "Announces progress whenever something you do advances an achievement (e.g. /love a critter, finishing a quest).",
                options = {
                    { type = "multiselect", label = "Categories:", width = 300,
                        allText = "All categories",
                        isSelected = function(value) return Module("achievementTracker"):IsCategoryTracked(value) end,
                        toggle = function(value, selected) Module("achievementTracker"):SetCategoryTracked(value, selected) end,
                        options = function()
                            local list = {}
                            for _, category in ipairs(Module("achievementTracker"):GetTopLevelCategories()) do
                                table.insert(list, { value = category.id, label = category.name })
                            end
                            return list
                        end },
                    { type = "button", label = "Rescan", width = 80, sameRow = true,
                        onClick = function() Module("achievementTracker"):BuildSnapshot() end },
                },
            },
        },
    },
    {
        title = "Extras",
        sections = {
            {
                module = "playground",
                options = {
                    { type = "checkbox", label = "Favorite toy button", path = { "playground", "showFavoriteToy" },
                        available = function() return BOLT.has.toys end },
                    { type = "toy", sameRow = true, requires = { "playground", "showFavoriteToy" },
                        available = function() return BOLT.has.toys end },
                    { type = "checkbox", label = "Close the game menu when using the toy", path = { "playground", "closeGameMenuOnCast" }, requires = { "playground", "showFavoriteToy" },
                        available = function() return BOLT.has.toys end },
                    { type = "checkbox", label = "Copy target's mount (/cm or keybind)", path = { "playground", "copyTargetMount" },
                        available = function() return BOLT.has.mountJournal end },
                },
            },
            {
                module = "soundMuter",
                description = "Mute individual game sounds by their numeric sound file ID.",
                options = {
                    { type = "button", label = "Manage Sounds", width = 150,
                        onClick = function() Module("soundMuter"):ShowManagementPopup() end },
                },
            },
            {
                module = "characterSnapshot",
                description = "Export a JSON time capsule of this character (level, money, /played, collections, achievement points and the Statistics tab).",
                options = {
                    { type = "button", label = "Export Snapshot (JSON)", width = 180,
                        onClick = function() Module("characterSnapshot"):ShowExportPopup() end },
                },
            },
            {
                module = "admin",
                options = {
                    { type = "button", label = "Admin Settings", width = 140,
                        onClick = function() Module("admin"):ShowPasswordPopup() end },
                },
            },
        },
    },
    {
        title = "Roleplay",
        sections = {
            {
                module = "roleplay",
                title = "Total RP 3",
                description = "Requires Total RP 3. A keybind toggles your IC/OOC status and can apply the extras below.",
                options = {
                    { type = "keybind", label = "Toggle IC/OOC:", binding = "BOLT_TOGGLE_TRP3_STATUS" },
                    { type = "checkbox", label = "Show the TRP toolbar when In Character, hide it when Out of Character", path = { "roleplay", "toggleTrpToolbar" } },
                    { type = "dropdown", label = "Edit Mode layout when IC:", width = 160, path = { "roleplay", "editModeProfileIndex" },
                        options = LayoutOptions("editModeProfileIndex") },
                    { type = "dropdown", label = "Edit Mode layout when OOC:", width = 160, path = { "roleplay", "editModeOOCProfileIndex" },
                        options = LayoutOptions("editModeOOCProfileIndex") },
                },
            },
            {
                module = "roleplay",
                title = "Everyday emotes",
                description = "One key per emote, aimed at your target if you have one. Total RP 3 not needed.",
                options = {
                    { type = "keybind", label = "Hello:", binding = "BOLT_EMOTE_HELLO" },
                    { type = "keybind", label = "Goodbye:", binding = "BOLT_EMOTE_BYE" },
                    { type = "keybind", label = "Thanks:", binding = "BOLT_EMOTE_THANKS" },
                    { type = "checkbox", label = "Thank players who buff you, never for heals (2 seconds later, out of combat and outside instances, once a minute per player)", path = { "roleplay", "autoThankBuffs" } },
                    { type = "keybind", label = "Sit:", binding = "BOLT_EMOTE_SIT" },
                },
            },
            {
                module = "transmogPresets",
                description = "Save transmog looks account-wide and stage them on any character at a Transmogrifier (/bolt transmog).",
                options = {
                    { type = "button", label = "Manage Presets", width = 160,
                        onClick = function() Module("transmogPresets"):ShowUI() end },
                },
            },
        },
    },
}

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local Widgets = {}

local function AddLabel(parent, text, font)
    local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    label:SetText(text)
    return label
end

local function SetWidgetEnabled(widget, enabled)
    if widget.SetEnabled then widget:SetEnabled(enabled) end
    widget:SetAlpha(enabled and 1 or 0.5)
end

function Widgets.checkbox(parent, option)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check.Text:SetFontObject("GameFontHighlight")
    check.Text:SetText(option.label)
    -- option.get/option.set bind it to something other than a saved setting (a CVar...).
    check:SetScript("OnClick", function(self)
        if option.set then
            option.set(self:GetChecked())
        else
            SetSetting(option.path, self:GetChecked())
        end
        Config:RefreshAll()
    end)
    check.Refresh = function(self)
        local value
        if option.get then value = option.get() else value = GetSetting(option.path) end
        self:SetChecked(value and true or false)
    end
    check.anchorRight = check.Text
    return check
end

-- A button that opens a menu; the shared shape for dropdowns and multi-selects.
local function MenuButton(parent, option, buildMenu, getText)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(1, 22)
    local label = AddLabel(holder, option.label)
    label:SetPoint("LEFT")
    -- A fixed label width lines a run of dropdowns up in a column.
    if option.labelWidth then
        label:SetWidth(option.labelWidth)
        label:SetJustifyH("LEFT")
    end

    local button = CreateFrame("DropdownButton", nil, holder, "WowStyle1DropdownTemplate")
    button:SetWidth(option.width or 160)
    button:SetPoint("LEFT", label, "RIGHT", 8, 0)
    button:SetupMenu(buildMenu)
    button:OverrideText(getText())
    holder:SetWidth((option.labelWidth or label:GetStringWidth()) + 8 + button:GetWidth())

    holder.SetEnabled = function(_, enabled) button:SetEnabled(enabled) end
    holder.Refresh = function() button:GenerateMenu() button:OverrideText(getText()) end
    holder.anchorRight = button
    return holder
end

-- Blizzard's own settings slider (with steppers and a value label on the right).
-- option.get/option.set bind it to something other than a saved setting.
function Widgets.slider(parent, option)
    local get = option.get or function() return GetSetting(option.path) end
    local set = option.set or function(value) SetSetting(option.path, value) end
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(1, 22)
    local label = AddLabel(holder, option.label)
    label:SetPoint("LEFT")

    local step = option.step or 1
    local slider = CreateFrame("Frame", nil, holder, "MinimalSliderWithSteppersTemplate")
    slider:SetWidth(option.width or 200)
    slider:SetPoint("LEFT", label, "RIGHT", 12, 0)
    local rightLabel = MinimalSliderWithSteppersMixin.Label.Right
    slider:Init(get() or option.min, option.min, option.max, (option.max - option.min) / step, {
        [rightLabel] = CreateMinimalSliderFormatter(rightLabel, option.format),
    })
    slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
        value = math.floor(value / step + 0.5) * step
        if value ~= get() then set(value) end
    end, holder)
    holder:SetWidth(label:GetStringWidth() + 12 + slider:GetWidth() + 40)

    holder.SetEnabled = function(_, enabled) slider:SetEnabled(enabled) end
    holder.Refresh = function() slider:SetValue(get() or option.min) end
    holder.anchorRight = slider
    return holder
end

function Widgets.dropdown(parent, option)
    local get = option.get or function() return GetSetting(option.path) end
    local set = option.set or function(value) SetSetting(option.path, value) end
    local function Text()
        local current = get()
        for _, entry in ipairs(option.options()) do
            if entry.value == current then return entry.label end
        end
        return "—"
    end
    local holder
    holder = MenuButton(parent, option, function(_, root)
        for _, entry in ipairs(option.options()) do
            root:CreateRadio(entry.label,
                function() return get() == entry.value end,
                function()
                    set(entry.value)
                    holder.Refresh()
                end)
        end
    end, Text)
    return holder
end

function Widgets.multiselect(parent, option)
    local function Text()
        local selected, all = {}, true
        for _, entry in ipairs(option.options()) do
            if option.isSelected(entry.value) then
                table.insert(selected, entry.label)
            else
                all = false
            end
        end
        if all and option.allText then return option.allText end
        if #selected == 0 then return "None" end
        if #selected > 3 then
            return ("%s, %s + %d more"):format(selected[1], selected[2], #selected - 2)
        end
        return table.concat(selected, ", ")
    end
    local holder
    holder = MenuButton(parent, option, function(_, root)
        for _, entry in ipairs(option.options()) do
            root:CreateCheckbox(entry.label,
                function() return option.isSelected(entry.value) end,
                function()
                    option.toggle(entry.value, not option.isSelected(entry.value))
                    holder.Refresh()
                end)
        end
    end, Text)
    return holder
end

-- A small heading inside a section, above a group of options.
function Widgets.header(parent, option)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(300, 22)
    local label = AddLabel(holder, option.label, "GameFontNormal")
    label:SetPoint("BOTTOMLEFT", 0, 2)
    return holder
end

function Widgets.button(parent, option)
    local button = BOLT:CreateButton(parent, option.label, option.width or 120, 22, option.onClick)
    button.anchorRight = button
    return button
end

function Widgets.color(parent, option)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(200, 22)
    local label = AddLabel(holder, option.label)
    label:SetPoint("LEFT")

    local swatch = CreateFrame("Button", nil, holder, "BackdropTemplate")
    swatch:SetSize(20, 20)
    swatch:SetPoint("LEFT", label, "RIGHT", 8, 0)
    swatch:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 8, insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })

    local function Apply(r, g, b)
        SetSetting(option.path, { r = r, g = g, b = b })
        swatch:SetBackdropColor(r, g, b, 1)
    end

    swatch:SetScript("OnClick", function()
        local color = GetSetting(option.path)
        ColorPickerFrame:SetupColorPickerAndShow({
            r = color.r, g = color.g, b = color.b,
            previousValues = { r = color.r, g = color.g, b = color.b },
            swatchFunc = function() Apply(ColorPickerFrame:GetColorRGB()) end,
            cancelFunc = function(previous) Apply(previous.r, previous.g, previous.b) end,
        })
    end)

    local reset = BOLT:CreateButton(holder, "Reset", 55, 20, function()
        Apply(option.default.r, option.default.g, option.default.b)
    end)
    reset:SetPoint("LEFT", swatch, "RIGHT", 6, 0)

    holder.SetEnabled = function(_, enabled)
        swatch:SetEnabled(enabled)
        reset:SetEnabled(enabled)
    end
    holder.Refresh = function()
        local color = GetSetting(option.path)
        swatch:SetBackdropColor(color.r, color.g, color.b, 1)
    end
    return holder
end

local function MarkerTexCoords(index)
    local i = index - 1
    local left, top = (i % 4) * 0.25, math.floor(i / 4) * 0.25
    return left, left + 0.25, top, top + 0.25
end

function Widgets.markers(parent, option)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(320, 22)
    local label = AddLabel(holder, option.label)
    label:SetPoint("LEFT")

    local buttons = {}
    local previous = label
    for index = 1, 8 do
        local button = CreateFrame("Button", nil, holder)
        button:SetSize(22, 22)
        button:SetPoint("LEFT", previous, "RIGHT", index == 1 and 8 or 4, 0)
        button:SetNormalTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
        button:GetNormalTexture():SetTexCoord(MarkerTexCoords(index))
        button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        button:SetScript("OnClick", function()
            SetSetting(option.path, index)
            holder.Refresh()
        end)
        button:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(MARKER_NAMES[index])
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", GameTooltip_Hide)
        buttons[index] = button
        previous = button
    end

    holder.SetEnabled = function(_, enabled)
        for _, button in ipairs(buttons) do button:SetEnabled(enabled) end
    end
    holder.Refresh = function()
        local selected = GetSetting(option.path)
        for index, button in ipairs(buttons) do
            button:SetAlpha(index == selected and 1 or 0.4)
        end
    end
    return holder
end

function Widgets.keybind(parent, option)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(260, 22)
    local label = AddLabel(holder, option.label)
    label:SetPoint("LEFT")

    local button = BOLT:CreateButton(holder, "", 130, 22)
    button:SetPoint("LEFT", label, "RIGHT", 8, 0)
    button:EnableKeyboard(false)

    local function Finish()
        button:EnableKeyboard(false)
        button:SetScript("OnKeyDown", nil)
        holder.Refresh()
    end

    button:SetScript("OnClick", function()
        button:SetText("Press a key...")
        button:EnableKeyboard(true)
        button:SetPropagateKeyboardInput(false)
        button:SetScript("OnKeyDown", function(_, key)
            if key == "ESCAPE" then Finish() return end
            if key:find("SHIFT$") or key:find("CTRL$") or key:find("ALT$") then return end
            local combo = (IsControlKeyDown() and "CTRL-" or "") .. (IsAltKeyDown() and "ALT-" or "")
                .. (IsShiftKeyDown() and "SHIFT-" or "") .. key
            for _, oldKey in ipairs({ GetBindingKey(option.binding) }) do
                SetBinding(oldKey, nil)
            end
            if SetBinding(combo, option.binding) then
                SaveBindings(GetCurrentBindingSet())
            else
                BOLT:Print("Couldn't bind " .. combo .. ".")
            end
            Finish()
        end)
    end)

    holder.Refresh = function()
        button:SetText(GetBindingKey(option.binding) or "Unbound")
    end
    return holder
end

-- Favorite toy picker: current toy + a button opening a searchable list.
function Widgets.toy(parent, option)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(330, 22)

    local choose = BOLT:CreateButton(holder, "Choose Toy", 110, 22, function() Config:ShowToyPicker() end)
    choose:SetPoint("LEFT")
    local icon = holder:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("LEFT", choose, "RIGHT", 10, 0)
    local name = AddLabel(holder, "", "GameFontHighlight")
    name:SetPoint("LEFT", icon, "RIGHT", 6, 0)

    holder.SetEnabled = function(_, enabled) choose:SetEnabled(enabled) end
    holder.Refresh = function()
        local toyID = BOLT:GetConfig("playground", "favoriteToyId")
        local _, toyName, toyIcon
        if toyID then
            _, toyName, toyIcon = C_ToyBox.GetToyInfo(toyID)
        end
        icon:SetTexture(toyIcon or "Interface\\Icons\\INV_Misc_QuestionMark")
        name:SetText(toyName or "None selected")
    end
    return holder
end

---------------------------------------------------------------------------
-- Toy picker
---------------------------------------------------------------------------

local TOY_ROW = 28

function Config:CreateToyPicker()
    local picker = BOLT:CreateDialog("BOLTToySelectionPopup", 420, 440, "Choose Favorite Toy")

    local search = CreateFrame("EditBox", nil, picker, "SearchBoxTemplate")
    search:SetSize(250, 22)
    search:SetPoint("TOPLEFT", 24, -48)
    search:HookScript("OnTextChanged", function() self:FilterToyPicker() end)
    picker.search = search

    local clear = BOLT:CreateButton(picker, "No Toy", 90, 22, function()
        Module("playground"):SetFavoriteToy(nil)
        picker:Hide()
        self:RefreshAll()
    end)
    clear:SetPoint("LEFT", search, "RIGHT", 12, 0)

    local scroll = CreateFrame("ScrollFrame", nil, picker, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -80)
    scroll:SetPoint("BOTTOMRIGHT", -36, 20)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(360, 1)
    scroll:SetScrollChild(content)
    picker.content = content
    picker.rows = {}

    self.toyPicker = picker
end

function Config:FilterToyPicker()
    local picker = self.toyPicker
    local query = picker.search:GetText():lower()
    local shown = 0
    for _, toy in ipairs(picker.toys) do
        if query == "" or toy.name:lower():find(query, 1, true) then
            shown = shown + 1
            local row = picker.rows[shown]
            if not row then
                row = CreateFrame("Button", nil, picker.content)
                row:SetSize(360, TOY_ROW)
                row:SetPoint("TOPLEFT", 0, -(shown - 1) * TOY_ROW)
                row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(22, 22)
                row.icon:SetPoint("LEFT", 4, 0)
                row.text = AddLabel(row, "", "GameFontHighlight")
                row.text:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
                row:SetScript("OnClick", function(self)
                    Module("playground"):SetFavoriteToy(self.toyID)
                    picker:Hide()
                    Config:RefreshAll()
                end)
                picker.rows[shown] = row
            end
            row.toyID = toy.id
            row.icon:SetTexture(toy.icon)
            row.text:SetText(toy.name)
            row:Show()
        end
    end
    for index = shown + 1, #picker.rows do
        picker.rows[index]:Hide()
    end
    picker.content:SetHeight(math.max(1, shown * TOY_ROW))
end

function Config:ShowToyPicker()
    if not self.toyPicker then
        self:CreateToyPicker()
    end
    self.toyPicker.toys = Module("playground"):GetCollectedToys()
    self.toyPicker.search:SetText("")
    self:FilterToyPicker()
    self.toyPicker:Show()
end

---------------------------------------------------------------------------
-- Page building
---------------------------------------------------------------------------

local function IsOptionEnabled(option)
    if option.enabledIf then return option.enabledIf() and true or false end
    return not option.requires or GetSetting(option.requires) and true or false
end

function Config:BuildSection(page, spec)
    local mod = Module(spec.module)
    local section = CreateFrame("Frame", nil, page.content)
    section.spec = spec
    section.mod = mod

    local title = AddLabel(section, spec.title or mod.displayName, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, 0)

    local y = -28
    if not mod.alwaysOn then
        local toggle = CreateFrame("CheckButton", nil, section, "UICheckButtonTemplate")
        toggle:SetSize(26, 26)
        toggle:SetPoint("TOPLEFT", 26, y)
        toggle.Text:SetFontObject("GameFontHighlight")
        toggle.Text:SetText("Enable")
        toggle:SetScript("OnClick", function(self)
            if self:GetChecked() and Module("editModeOptions") then
                Module("editModeOptions"):EnsureSomethingOn(spec.module)
            end
            BOLT:SetModuleEnabled(spec.module, self:GetChecked())
            Config:RefreshAll()
        end)
        section.toggle = toggle
        y = y - ROW_HEIGHT
    end
    section.headerHeight = -y

    local body = CreateFrame("Frame", nil, section)
    body:SetPoint("TOPLEFT", 0, y)
    body:SetPoint("RIGHT")
    section.body = body
    section.widgets = {}

    -- Sections whose options live in Edit Mode: only the switch above and a button here.
    local options = spec.options or {}
    if type(options) == "function" then options = options() end
    local text = spec.description
    if spec.editMode and BOLT.EditMode and BOLT.EditMode.available then
        local button = { type = "button", label = "Open Edit Mode", width = 150, onClick = OpenEditMode }
        if spec.keepOptions then
            local all = { button }
            for _, option in ipairs(options) do table.insert(all, option) end
            options = all
        else
            options = { button }
        end
        text = (text and text .. "\n\n" or "") .. "|cffffd100Options in Edit Mode:|r " .. spec.editMode
    end
    local warning = spec.warning and spec.warning()
    if warning then
        text = (text and text .. "\n\n" or "") .. warning
    end
    if BOLT:IsLayoutModule(spec.module) then
        text = (text and text .. "\n" or "") .. "|cff888888Saved with your current Edit Mode layout, for all your characters.|r"
    end

    local by = 0
    if text then
        local description = AddLabel(body, text)
        description:SetPoint("TOPLEFT", 30, by)
        description:SetWidth(540)
        description:SetJustifyH("LEFT")
        by = by - math.max(ROW_HEIGHT - 6, description:GetStringHeight() + 10)
    end

    local previous
    for _, option in ipairs(options) do
        -- `available` hides options for systems this client lacks (e.g. on WoW: Forever).
        if not option.available or option.available() then
            local widget = Widgets[option.type](body, option)
            widget.option = option
            if option.sameRow and previous then
                widget:SetPoint("LEFT", previous.anchorRight or previous, "RIGHT", 12, 0)
            else
                widget:SetPoint("TOPLEFT", OPTION_X + (option.indent or 0) - (option.type == "checkbox" and 4 or 0), by)
                by = by - ROW_HEIGHT
            end
            table.insert(section.widgets, widget)
            previous = widget
        end
    end

    section.bodyHeight = -by
    body:SetHeight(math.max(1, section.bodyHeight))
    table.insert(page.sections, section)
end

function Config:LayoutPage(page)
    local y = -56
    for _, section in ipairs(page.sections) do
        local expanded = BOLT:IsModuleEnabled(section.spec.module)
        section.body:SetShown(expanded)
        local height = section.headerHeight + (expanded and section.bodyHeight or 0)
        section:ClearAllPoints()
        section:SetPoint("TOPLEFT", 0, y)
        section:SetPoint("RIGHT")
        section:SetHeight(height)
        y = y - height - 12
    end
    page.content:SetHeight(-y + 20)
end

function Config:BuildPage(definition)
    local panel = CreateFrame("Frame")
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -26, 4)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(640, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(_, width) content:SetWidth(width) end)

    local heading = AddLabel(content, definition.title, "GameFontNormalHuge")
    heading:SetPoint("TOPLEFT", 16, -16)

    local page = { panel = panel, content = content, sections = {}, title = definition.title }
    for _, spec in ipairs(definition.sections) do
        if Module(spec.module) then
            self:BuildSection(page, spec)
        end
    end
    panel:SetScript("OnShow", function() self:RefreshAll() end)
    return page
end

function Config:BuildMainPanel()
    local panel = CreateFrame("Frame")
    local heading = AddLabel(panel, "B.O.L.T", "GameFontNormalHuge")
    heading:SetPoint("TOPLEFT", 16, -16)

    local version = AddLabel(panel, "Brittle and Occasionally Lethal Tweaks - v" .. BOLT.version, "GameFontHighlight")
    version:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -8)

    local help = AddLabel(panel, "Pick a category on the left to configure each module. Type /bolt help for chat commands."
        .. "\n\nEdit Mode: B.O.L.T's frames (camp panel, swing timer) move like Blizzard's, and selecting a Blizzard frame shows a B.O.L.T block with what B.O.L.T can do to it. Options for those live only there; these pages turn the modules on and off."
        .. (BOLT.isForever and "\n\nRunning on WoW: Forever - modules for modern-only systems are hidden." or ""))
    help:SetPoint("TOPLEFT", version, "BOTTOMLEFT", 0, -16)
    help:SetWidth(560)
    help:SetJustifyH("LEFT")

    local reload = BOLT:CreateButton(panel, "Reload UI", 120, 25, ReloadUI)
    reload:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -16)
    return panel
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------

function Config:RefreshAll()
    for _, page in ipairs(self.pages or {}) do
        for _, section in ipairs(page.sections) do
            if section.toggle then
                section.toggle:SetChecked(BOLT:IsModuleEnabled(section.spec.module))
            end
            for _, widget in ipairs(section.widgets) do
                if widget.Refresh then widget:Refresh() end
                SetWidgetEnabled(widget, IsOptionEnabled(widget.option))
            end
        end
        self:LayoutPage(page)
    end
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

function Config:OnEnable()
    if self.category then return end

    local main = Settings.RegisterCanvasLayoutCategory(self:BuildMainPanel(), "B.O.L.T")
    self.pages = {}
    for _, definition in ipairs(PAGES) do
        local page = self:BuildPage(definition)
        if #page.sections > 0 then
            Settings.RegisterCanvasLayoutSubcategory(main, page.panel, definition.title)
            table.insert(self.pages, page)
        end
    end
    Settings.RegisterAddOnCategory(main)
    self.category = main
    self:RefreshAll()
end

-- Opening the settings panel is protected in combat (ADDON_ACTION_BLOCKED on OpenSettingsPanel): wait for
-- combat to end, then open it.
function Config:Open()
    if InCombatLockdown() then
        if not self.openAfterCombat then
            self.openAfterCombat = CreateFrame("Frame")
            self.openAfterCombat:SetScript("OnEvent", function(frame)
                frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
                Config:Open()
            end)
        end
        if not self.openAfterCombat:IsEventRegistered("PLAYER_REGEN_ENABLED") then
            self.openAfterCombat:RegisterEvent("PLAYER_REGEN_ENABLED")
            BOLT:Print("Settings will open when combat ends.")
        end
        return
    end
    Settings.OpenToCategory(self.category:GetID())
end

BOLT:RegisterModule("config", Config)
