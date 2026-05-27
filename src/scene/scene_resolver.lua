local defaultCharacters = require("data.characterindex")
local clocks = require("data.clocks")
local locations = require("data.locations")
local sceneTags = require("data.scene_tags")
local sceneTypes = require("data.scene_types")
local stakes = require("data.stakes")
local zones = require("data.zones")

local sceneResolver = {}

local function lookup(collection, id, fallback)
    return collection[id] or fallback or {}
end

local function uniqueAppend(values, value)
    for _, existing in ipairs(values) do
        if existing == value then
            return
        end
    end

    table.insert(values, value)
end

local function appendList(values, list)
    for _, value in ipairs(list or {}) do
        uniqueAppend(values, value)
    end
end

local function resolveTag(id)
    local tag = lookup(sceneTags, id, { label = id })
    return tag.label or id
end

local function resolveCharacterName(id, characters)
    local character = characters[id]
    if not character then
        return nil
    end

    return character.name or id
end

local function resolveLocationName(id)
    local location = locations[id]
    if location then
        return location.name
    end

    local zone = zones[id]
    if zone then
        return zone.name
    end

    return id
end

local function resolveCentralCharacter(entry, characters)
    local character = characters[entry.character]
    if entry.character and not character then
        return nil
    end
    character = character or {}

    return {
        key = entry.character,
        id = character.id,
        name = entry.name or character.name or entry.character,
        portrait = entry.portrait or character.portrait,
        fullArt = entry.fullArt or character.fullArt,
        rootId = character.rootId,
        root = character.root,
        scene = entry.sceneLabel or resolveLocationName(entry.scene),
        status = entry.status or "",
    }
end

local function resolveZone(entry, characters)
    local zone = lookup(zones, entry.zone, { name = entry.zone })
    local resolvedCharacters = {}

    for _, characterId in ipairs(entry.characters or {}) do
        local characterName = resolveCharacterName(characterId, characters)
        if characterName then
            table.insert(resolvedCharacters, characterName)
        end
    end

    return {
        name = entry.name or zone.name or entry.zone,
        characters = resolvedCharacters,
    }
end

local function resolveClock(entry)
    local clock = lookup(clocks, entry.clock, { name = entry.clock, segments = entry.segments or 4 })

    return {
        name = entry.name or clock.name or entry.clock,
        segments = entry.segments or clock.segments or 4,
        filled = entry.filled or 0,
    }
end

local function hasClockEntry(clockEntries, clockId)
    for _, entry in ipairs(clockEntries or {}) do
        if entry.clock == clockId then
            return true
        end
    end

    return false
end

function sceneResolver.resolve(sceneDefinition, options)
    local characters = options and options.characters or defaultCharacters
    local sceneType = lookup(sceneTypes, sceneDefinition.type, { label = sceneDefinition.type })
    local location = lookup(locations, sceneDefinition.location, { name = sceneDefinition.location })

    local tagIds = {}
    appendList(tagIds, sceneType.defaultTags)
    appendList(tagIds, location.tags)
    appendList(tagIds, sceneDefinition.tags)

    local resolvedTags = {}
    for _, tagId in ipairs(tagIds) do
        table.insert(resolvedTags, resolveTag(tagId))
    end

    local resolvedCharacters = {}
    for _, entry in ipairs(sceneDefinition.centralCharacters or {}) do
        local character = resolveCentralCharacter(entry, characters)
        if character then
            table.insert(resolvedCharacters, character)
        end
    end

    local resolvedStakes = {}
    for _, stakeId in ipairs(sceneDefinition.stakes or {}) do
        table.insert(resolvedStakes, stakes[stakeId] or stakeId)
    end

    local resolvedClocks = {}
    local defaultClockIds = sceneType.defaultClocks or {}
    for _, clockId in ipairs(defaultClockIds) do
        if not hasClockEntry(sceneDefinition.clocks, clockId) then
            table.insert(resolvedClocks, resolveClock({ clock = clockId }))
        end
    end

    for _, clockEntry in ipairs(sceneDefinition.clocks or {}) do
        table.insert(resolvedClocks, resolveClock(clockEntry))
    end

    local zoneEntries = sceneDefinition.zones
    if not zoneEntries then
        zoneEntries = {}
        for _, zoneId in ipairs(location.defaultZones or {}) do
            table.insert(zoneEntries, { zone = zoneId })
        end
    end

    local resolvedZones = {}
    for _, zoneEntry in ipairs(zoneEntries) do
        table.insert(resolvedZones, resolveZone(zoneEntry, characters))
    end

    return {
        type = sceneType.label or sceneDefinition.type,
        location = location.name or sceneDefinition.location,
        tags = resolvedTags,
        centralCharacters = resolvedCharacters,
        stakes = resolvedStakes,
        clocks = resolvedClocks,
        zones = resolvedZones,
    }
end

return sceneResolver
