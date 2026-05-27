local sfxDefinitions = require("data.audio.sfx")
local sfxBus = require("src.audio.sfx_bus")

local sfx = {
    activeSources = {},
    sources = {},
}

function sfx.load()
    for id, definition in pairs(sfxDefinitions) do
        if love.filesystem.getInfo(definition.path) then
            sfx.sources[id] = love.audio.newSource(definition.path, "static")
        end
    end
end

function sfx.play(id)
    local definition = sfxDefinitions[id]
    local source = sfx.sources[id]

    if not definition or not source or not sfxBus.canPlay(id) then
        return
    end

    local instance = source:clone()
    instance:setVolume(sfxBus.getVolume(definition.volume))
    instance:play()
    table.insert(sfx.activeSources, instance)

    sfxBus.markPlayed(id, definition.cooldown)
end

function sfx.update()
    for index = #sfx.activeSources, 1, -1 do
        if not sfx.activeSources[index]:isPlaying() then
            table.remove(sfx.activeSources, index)
        end
    end
end

return sfx
