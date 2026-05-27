local sfx = require("src.audio.sfx")
local sfxBus = require("src.audio.sfx_bus")

local audio = {}

function audio.load()
    sfx.load()
end

function audio.update(dt)
    sfxBus.update(dt)
    sfx.update()
end

return audio
