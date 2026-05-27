local theme = require("src.ui.theme")

local primitives = {}
local images = {}

function primitives.setColor(color, alpha)
    love.graphics.setColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

function primitives.label(text, x, y, font, color)
    love.graphics.setFont(font)
    primitives.setColor(color)
    love.graphics.print(text, x, y)
end

function primitives.panel(x, y, width, height)
    primitives.setColor(theme.colors.panel, 0.86)
    love.graphics.rectangle("fill", x, y, width, height, 8, 8)
    primitives.setColor(theme.colors.branch, 0.55)
    love.graphics.rectangle("line", x, y, width, height, 8, 8)
end

function primitives.image(path)
    if not path or not love.filesystem.getInfo(path) then
        return nil
    end

    if not images[path] then
        images[path] = love.graphics.newImage(path)
    end

    return images[path]
end

function primitives.tag(text, x, y)
    local font = theme.fonts.small
    local width = font:getWidth(text) + 22
    local height = 30

    primitives.setColor(theme.colors.rail)
    love.graphics.rectangle("fill", x, y, width, height, 5, 5)
    primitives.setColor(theme.colors.accent, 0.6)
    love.graphics.rectangle("line", x, y, width, height, 5, 5)
    primitives.label(text, x + 11, y + (height - font:getHeight()) / 2, font, theme.colors.text)

    return x + width + 8
end

function primitives.characterToken(name, x, y)
    local font = theme.fonts.small
    local width = font:getWidth(name) + 20
    local height = 28

    primitives.setColor(theme.colors.background, 0.78)
    love.graphics.rectangle("fill", x, y, width, height, 14, 14)
    primitives.setColor(theme.colors.accent, 0.85)
    love.graphics.circle("fill", x + 14, y + height / 2, 4)
    primitives.label(name, x + 24, y + (height - font:getHeight()) / 2, font, theme.colors.mutedText)

    return y + height + 8
end

return primitives
