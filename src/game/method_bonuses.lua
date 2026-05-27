local methodBonuses = {}

local function addBonus(bonuses, label, value)
    bonuses[label] = (bonuses[label] or 0) + value
end

local function collectFromHistory(bonuses, history)
    for _, bonusSet in ipairs(history.mbonus or {}) do
        for label, value in pairs(bonusSet) do
            addBonus(bonuses, label, value)
        end
    end
end

function methodBonuses.fromCharacter(character)
    local bonuses = {}

    if character and character.root then
        collectFromHistory(bonuses, character.root)
    end

    return bonuses
end

return methodBonuses
