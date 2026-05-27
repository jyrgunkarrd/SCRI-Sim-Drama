local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local sceneHeader = {}

function sceneHeader.draw(scene, x, y)
    primitives.label(scene.type, x, y, theme.fonts.title, theme.colors.accent)
    primitives.label(scene.location, x, y + 38, theme.fonts.row, theme.colors.text)

    local tagX = x
    local tagY = y + 72
    for _, tag in ipairs(scene.tags) do
        tagX = primitives.tag(tag, tagX, tagY)
    end
end

return sceneHeader
