local historyIndex = require("data.historyindex")

local characterRoots = {}

local function collectRoots()
    local roots = {}

    for id, history in pairs(historyIndex) do
        if history.category == "Roots" then
            table.insert(roots, {
                id = id,
                definition = history,
            })
        end
    end

    table.sort(roots, function(a, b)
        return a.id < b.id
    end)

    return roots
end

function characterRoots.assign(characters, rng)
    local roots = collectRoots()

    for _, character in pairs(characters) do
        if character.category == "agents" and not character.root then
            local root = rng:pick(roots)

            if root then
                character.rootId = root.id
                character.root = root.definition
            end
        end
    end
end

return characterRoots
