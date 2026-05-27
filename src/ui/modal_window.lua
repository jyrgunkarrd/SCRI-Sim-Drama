local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local modalWindow = {}

function modalWindow.draw(title, width, height)
    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()
    local x = (screenWidth - width) / 2
    local y = (screenHeight - height) / 2

    primitives.setColor(theme.colors.background, 0.58)
    love.graphics.rectangle("fill", 0, 0, screenWidth, screenHeight)

    primitives.panel(x, y, width, height)

    local titleX = x + 24
    local titleY = y + 22
    local titleWidth = theme.fonts.title:getWidth(title)
    local titleHeight = theme.fonts.title:getHeight()
    local dividerX = titleX + titleWidth + 14
    local dividerRight = x + width - 24
    local dividerWidth = math.max(0, dividerRight - dividerX)

    primitives.label(title, titleX, titleY, theme.fonts.title, theme.colors.accent)
    primitives.setColor(theme.colors.accent)
    love.graphics.rectangle("fill", dividerX, titleY, dividerWidth, titleHeight)

    return {
        x = x,
        y = y,
        width = width,
        height = height,
    }
end

return modalWindow
