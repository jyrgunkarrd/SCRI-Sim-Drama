local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local zoneBoard = {}

local function drawZone(zone, x, y, width, height)
    primitives.setColor(theme.colors.rail, 0.72)
    love.graphics.rectangle("fill", x, y, width, height, 8, 8)
    primitives.setColor(theme.colors.branch, 0.65)
    love.graphics.rectangle("line", x, y, width, height, 8, 8)

    primitives.label(zone.name, x + 18, y + 16, theme.fonts.row, theme.colors.text)

    local tokenY = y + 58
    for _, character in ipairs(zone.characters) do
        tokenY = primitives.characterToken(character, x + 18, tokenY)
    end
end

function zoneBoard.draw(zones, x, y, width, height)
    primitives.panel(x, y, width, height)
    primitives.label("Scene Field", x + 18, y + 16, theme.fonts.row, theme.colors.accent)

    local zoneGap = 18
    local zoneWidth = (width - 54) / 2
    local zoneHeight = (height - 88) / 2

    for index, zone in ipairs(zones) do
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        local zoneX = x + 18 + column * (zoneWidth + zoneGap)
        local zoneY = y + 58 + row * (zoneHeight + zoneGap)

        drawZone(zone, zoneX, zoneY, zoneWidth, zoneHeight)
    end
end

return zoneBoard
