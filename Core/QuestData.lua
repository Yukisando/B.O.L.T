-- B.O.L.T Quest data
-- Questie's quest database (the QuestieDB addon, installed with Questie), read through its public
-- API for the Quests modules: where a quest's objectives and turn-in are, the chain a quest
-- belongs to, which items quests use. QuestieDB is optional: without it Lib() is nil and the
-- modules that need it say so in their settings.

local ADDON_NAME, BOLT = ...

local QuestData = {}
BOLT.QuestData = QuestData

-- The QuestieDB contract this file is written against (QuestieDB's src/api.lua, contract 6).
local CONTRACT = 6
local MAX_CHAIN = 30

local lib, tried

function QuestData:Lib()
    if not tried then
        tried = true
        if type(GetLibQuestieDB) == "function" then
            local ok, result = pcall(GetLibQuestieDB, CONTRACT, ADDON_NAME)
            if ok and type(result) == "table" and result.Quest then lib = result end
        end
    end
    return lib
end

function QuestData:MissingText()
    if self:Lib() then return nil end
    return "|cffff6060Needs QuestieDB, the quest database that comes with Questie. Install or enable Questie, then /reload.|r"
end

-- One field of one entity; QuestieDB data can be missing or malformed for new Forever quests.
local function Read(entity, field, id)
    local reader = entity and entity[field]
    if not reader or not id then return nil end
    local ok, value = pcall(reader, id)
    if ok then return value end
end

local function QuestField(field, id) return lib and Read(lib.Quest, field, id) end

-- QuestieDB's number fields read 0 when empty, never nil (its src/meta/normalize.lua).
local function QuestNumber(field, id)
    local value = QuestField(field, id)
    if type(value) == "number" and value ~= 0 then return value end
end

-- Race masks can carry a bit above 32 (4294967373 = Alliance races + 2^32); WoW's bit library
-- works on 32 bits, so only the low 32 are compared.
local function Mask(value)
    if type(value) ~= "number" or value <= 0 then return nil end
    value = value % 4294967296
    return value > 0 and value or nil
end

---------------------------------------------------------------------------
-- Who can take a quest
---------------------------------------------------------------------------

local raceBit, classBit

local function PlayerBits()
    if raceBit then return end
    local raceID = select(3, UnitRace("player"))
    local classID = select(3, UnitClass("player"))
    raceBit = raceID and bit.lshift(1, raceID - 1) or 0
    classBit = classID and bit.lshift(1, classID - 1) or 0
end

local forPlayer = {}

function QuestData:IsForPlayer(questID)
    if not self:Lib() or not questID then return false end
    local cached = forPlayer[questID]
    if cached ~= nil then return cached end
    PlayerBits()
    local ok = QuestField("name", questID) ~= nil
    local races = Mask(QuestField("requiredRaces", questID))
    if ok and races and raceBit > 0 and bit.band(races, raceBit) == 0 then ok = false end
    local classes = Mask(QuestField("requiredClasses", questID))
    if ok and classes and classBit > 0 and bit.band(classes, classBit) == 0 then ok = false end
    forPlayer[questID] = ok
    return ok
end

function QuestData:QuestName(questID)
    local title = C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID)
    if title and title ~= "" then return title end
    return QuestField("name", questID) or ("Quest #" .. tostring(questID))
end

function QuestData:QuestLevel(questID)
    return QuestNumber("questLevel", questID) or 0
end

---------------------------------------------------------------------------
-- Zones
---------------------------------------------------------------------------

-- QuestieDB keys spawns by area ID; the client names areas the same way it names the zone
-- you're in, so names are compared rather than mapping area IDs to map IDs.
local areaNames = {}

function QuestData:AreaName(areaID)
    local name = areaNames[areaID]
    if name == nil then
        name = C_Map.GetAreaInfo and C_Map.GetAreaInfo(areaID) or false
        areaNames[areaID] = name
    end
    return name or nil
end

-- Names of the zone you're in: the zone itself and, on a smaller map (a city district, a cave),
-- the zone that holds it.
function QuestData:CurrentZoneNames()
    local names = {}
    local function Add(name) if name and name ~= "" then names[name] = true end end
    Add(GetRealZoneText())
    local mapID = C_Map.GetBestMapForUnit("player")
    local depth = 0
    while mapID and depth < 4 do
        local info = C_Map.GetMapInfo(mapID)
        if not info then break end
        Add(info.name)
        if not info.mapType or info.mapType <= Enum.UIMapType.Zone then break end
        mapID, depth = info.parentMapID, depth + 1
    end
    return names
end

local spawnAreas = { Npc = {}, Object = {} }

local function AddSpawnAreas(kind, id, into)
    local cache = spawnAreas[kind]
    local areas = cache[id]
    if areas == nil then
        areas = {}
        local spawns = Read(lib[kind], "spawns", id)
        if type(spawns) == "table" then
            for areaID in pairs(spawns) do areas[#areas + 1] = areaID end
        end
        cache[id] = areas
    end
    for _, areaID in ipairs(areas) do into[areaID] = true end
end

local function AddList(kind, list, into)
    if type(list) ~= "table" then return end
    for _, id in ipairs(list) do
        if type(id) == "number" then AddSpawnAreas(kind, id, into) end
    end
end

local function AddItemAreas(itemID, into)
    AddList("Npc", Read(lib.Item, "npcDrops", itemID), into)
    AddList("Object", Read(lib.Item, "objectDrops", itemID), into)
    AddList("Npc", Read(lib.Item, "vendors", itemID), into)
end

local areaCache = { [true] = {}, [false] = {} }

-- Area IDs where a quest is done: its turn-in when it's complete, otherwise where its
-- objectives are (falling back to the turn-in for "go and talk to" quests). Nil when the
-- database knows nothing about it.
function QuestData:QuestAreas(questID, complete)
    if not self:Lib() then return nil end
    complete = complete and true or false
    local cached = areaCache[complete][questID]
    if cached ~= nil then return cached or nil end

    local areas = {}
    if not complete then
        local objectives = QuestField("objectives", questID)
        if type(objectives) == "table" then
            for _, entry in ipairs(objectives[1] or {}) do AddSpawnAreas("Npc", entry[1], areas) end
            for _, entry in ipairs(objectives[2] or {}) do AddSpawnAreas("Object", entry[1], areas) end
            for _, entry in ipairs(objectives[3] or {}) do AddItemAreas(entry[1], areas) end
            for _, entry in ipairs(objectives[5] or {}) do AddList("Npc", entry[1], areas) end
        end
        local trigger = QuestField("triggerEnd", questID)
        if type(trigger) == "table" and type(trigger[2]) == "table" then
            for areaID in pairs(trigger[2]) do areas[areaID] = true end
        end
    end
    if not next(areas) then
        local finishers = QuestField("finishedBy", questID)
        if type(finishers) == "table" then
            AddList("Npc", finishers[1], areas)
            AddList("Object", finishers[2], areas)
        end
    end

    areaCache[complete][questID] = next(areas) and areas or false
    return next(areas) and areas or nil
end

---------------------------------------------------------------------------
-- Chains
---------------------------------------------------------------------------

-- QuestieDB only stores what a quest needs before it, so "what comes after" is an index built
-- once over every quest, a slice per frame after login so it doesn't hitch.
local successors, indexing, indexError
local indexCallbacks = {}
local indexStats = { quests = 0, links = 0 }

-- "missing" (no QuestieDB), "idle", "building", "ready" or "failed", with details for /bolt chains.
function QuestData:IndexState()
    if not self:Lib() then return "missing" end
    if successors then return "ready", indexStats end
    if indexError then return "failed", indexError end
    return indexing and "building" or "idle", indexStats
end

function QuestData:BuildIndex(onReady)
    if successors then
        if onReady then onReady() end
        return
    end
    if onReady then indexCallbacks[#indexCallbacks + 1] = onReady end
    if indexing or not self:Lib() then return end
    indexing = true
    local ok, ids = pcall(lib.Quest.GetAllIds)
    if not ok or type(ids) ~= "table" then
        indexing, indexError = false, "GetAllIds: " .. tostring(ids)
        return
    end
    indexStats.quests = #ids
    local index, position = {}, 1
    local function Link(before, after)
        local list = index[before]
        if not list then list = {}; index[before] = list end
        list[#list + 1] = after
        indexStats.links = indexStats.links + 1
    end
    local ticker
    ticker = C_Timer.NewTicker(0, function()
        local last = math.min(position + 400, #ids)
        for i = position, last do
            local id = ids[i]
            for _, field in ipairs({ "preQuestGroup", "preQuestSingle" }) do
                local list = QuestField(field, id)
                if type(list) == "table" then
                    for _, before in ipairs(list) do
                        if type(before) == "number" then Link(before, id) end
                    end
                end
            end
        end
        position = last + 1
        indexStats.done = position - 1
        if position > #ids then
            ticker:Cancel()
            successors, indexing = index, false
            for _, callback in ipairs(indexCallbacks) do pcall(callback) end
            indexCallbacks = {}
        end
    end)
end

-- A quest in your log or already done is yours whatever the race and class masks say (Forever's
-- race bits needn't match QuestieDB's).
local function Mine(id)
    return C_QuestLog.GetLogIndexForQuestID(id) ~= nil or C_QuestLog.IsQuestFlaggedCompleted(id)
end

function QuestData:Knows(questID)
    return self:Lib() ~= nil and QuestField("name", questID) ~= nil
end

local function Usable(id)
    if not (Mine(id) or QuestData:IsForPlayer(id)) then return false end
    -- Breadcrumbs are optional detours, not steps.
    return QuestNumber("breadcrumbForQuestId", id) == nil
end

local function Before(id)
    local out = {}
    for _, field in ipairs({ "preQuestGroup", "preQuestSingle" }) do
        local list = QuestField(field, id)
        if type(list) == "table" then
            for _, p in ipairs(list) do if p ~= id and Usable(p) then out[#out + 1] = p end end
        end
    end
    return out
end

local function After(id)
    local out, seen = {}, {}
    local function Add(n)
        if n and n ~= id and not seen[n] and Usable(n) then seen[n] = true; out[#out + 1] = n end
    end
    for _, n in ipairs(successors and successors[id] or {}) do Add(n) end
    Add(QuestNumber("nextQuestInChain", id))
    return out
end

-- What the database links a quest to, for /bolt chains.
function QuestData:Links(questID)
    return Before(questID), After(questID)
end

local chainCache = {}

-- The ordered quest IDs of the chain around questID, or nil when it isn't part of one (or the
-- index isn't ready yet). Back to the chain's first quests, then forward from them; a quest
-- that also needs a quest from outside the chain is a meeting point of two chains and left out.
function QuestData:Chain(questID)
    if not successors or not questID or not self:Lib() then return nil end
    local cached = chainCache[questID]
    if cached ~= nil then return cached or nil end
    if not self:Knows(questID) then return nil end

    local seen, roots = {}, {}
    local function Back(id, depth)
        if seen[id] or depth > MAX_CHAIN then return end
        seen[id] = true
        local preds = Before(id)
        for _, p in ipairs(preds) do Back(p, depth + 1) end
        if #preds == 0 then roots[#roots + 1] = id end
    end
    Back(questID, 0)

    local reach, todo = {}, {}
    for id in pairs(seen) do reach[id] = true; todo[#todo + 1] = id end
    local count = 0
    while #todo > 0 and count < MAX_CHAIN * 3 do
        count = count + 1
        for _, n in ipairs(After(table.remove(todo))) do
            if not reach[n] then reach[n] = true; todo[#todo + 1] = n end
        end
    end
    local function IsJoin(id)
        if seen[id] then return false end
        local group = QuestField("preQuestGroup", id)
        for _, p in ipairs(type(group) == "table" and group or {}) do
            if Usable(p) and not reach[p] then return true end
        end
        return false
    end

    local nodes, size = {}, 0
    local function Add(id)
        if nodes[id] or size >= MAX_CHAIN then return false end
        -- Alternatives (pick one of two quests): only the first one found counts.
        local exclusive = QuestField("exclusiveTo", id)
        for _, other in ipairs(type(exclusive) == "table" and exclusive or {}) do
            if nodes[other] then return false end
        end
        nodes[id], size = true, size + 1
        return true
    end
    local walked = {}
    local function Forward(id)
        if walked[id] then return end
        walked[id] = true
        for _, n in ipairs(After(id)) do
            if not IsJoin(n) and (nodes[n] or Add(n)) then Forward(n) end
        end
    end
    Add(questID)
    for _, root in ipairs(roots) do
        Add(root)
        Forward(root)
    end
    for id in pairs(seen) do Add(id) end

    -- Order: a quest after everything it needs, ties by level then ID.
    local needs, children = {}, {}
    for id in pairs(nodes) do needs[id], children[id] = 0, {} end
    for id in pairs(nodes) do
        for _, p in ipairs(Before(id)) do
            if nodes[p] then
                needs[id] = needs[id] + 1
                table.insert(children[p], id)
            end
        end
    end
    local ready = {}
    for id in pairs(nodes) do if needs[id] == 0 then ready[#ready + 1] = id end end
    local function Earlier(a, b)
        local la, lb = self:QuestLevel(a), self:QuestLevel(b)
        if la ~= lb then return la < lb end
        return a < b
    end
    local list, placed = {}, {}
    while #ready > 0 do
        table.sort(ready, Earlier)
        local id = table.remove(ready, 1)
        list[#list + 1], placed[id] = id, true
        for _, c in ipairs(children[id]) do
            needs[c] = needs[c] - 1
            if needs[c] == 0 then ready[#ready + 1] = c end
        end
    end
    -- A loop in the data: whatever is left goes last.
    local rest = {}
    for id in pairs(nodes) do if not placed[id] then rest[#rest + 1] = id end end
    table.sort(rest, Earlier)
    for _, id in ipairs(rest) do list[#list + 1] = id end

    local chain = #list >= 2 and list or false
    chainCache[questID] = chain
    return chain or nil
end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------

-- Item IDs a quest uses: objective items, the item its giver hands you (a letter to deliver),
-- items it needs to start, and the item a spell objective is cast with.
function QuestData:QuestItems(questID)
    local items = {}
    if not self:Lib() then return items end
    local objectives = QuestField("objectives", questID)
    if type(objectives) == "table" then
        for _, entry in ipairs(objectives[3] or {}) do items[#items + 1] = entry[1] end
        for _, entry in ipairs(objectives[6] or {}) do
            if type(entry[3]) == "number" then items[#items + 1] = entry[3] end
        end
    end
    local source = QuestNumber("sourceItemId", questID)
    if source then items[#items + 1] = source end
    for _, id in ipairs(QuestField("requiredSourceItems", questID) or {}) do items[#items + 1] = id end
    return items
end

-- Quests the database says use this item, and the quest it starts.
function QuestData:ItemQuests(itemID)
    if not self:Lib() then return nil, nil end
    local related = Read(lib.Item, "relatedQuests", itemID)
    local starts = Read(lib.Item, "startQuest", itemID)
    return type(related) == "table" and next(related) and related or nil, type(starts) == "number" and starts > 0 and starts or nil
end
