local characterIndex = require("data.characterindex")
local characterRoots = require("src.game.character_roots")
local random = require("src.game.random")

local gameState = {}

local function copyValue(value)
    if type(value) ~= "table" then
        return value
    end

    local copied = {}
    for key, child in pairs(value) do
        copied[key] = copyValue(child)
    end

    return copied
end

function gameState.load(seed)
    local state = {
        characters = copyValue(characterIndex),
        rng = random.new(seed),
    }

    characterRoots.assign(state.characters, state.rng)

    return state
end

return gameState
