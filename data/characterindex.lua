local characterFiles = {
    "data.characters.agents",
    "data.characters.enemies",
    "data.characters.allies",
    "data.characters.neutral",
}

local characterIndex = {}

local function buildPortraitPath(character)
    if not character.category or not character.id then
        return nil
    end

    return "assets/images/characters/" .. character.category .. "/" .. character.id .. ".png"
end

local function buildFullArtPath(character)
    if not character.category or not character.id then
        return nil
    end

    return "assets/images/characters/" .. character.category .. "/" .. character.id .. "full.png"
end

for _, file in ipairs(characterFiles) do
    local characters = require(file)

    for id, character in pairs(characters) do
        character.portrait = buildPortraitPath(character)
        character.fullArt = buildFullArtPath(character)
        characterIndex[id] = character
    end
end

return characterIndex
