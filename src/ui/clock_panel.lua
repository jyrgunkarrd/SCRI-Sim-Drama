local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local clockPanel = {}

local function drawClock(clock, x, y, width)
    primitives.label(clock.name, x, y, theme.fonts.small, theme.colors.text)

    local segmentGap = 5
    local segmentWidth = (width - segmentGap * (clock.segments - 1)) / clock.segments
    local segmentY = y + 26

    for index = 1, clock.segments do
        local segmentX = x + (index - 1) * (segmentWidth + segmentGap)

        if index <= clock.filled then
            primitives.setColor(theme.colors.accent)
        else
            primitives.setColor(theme.colors.branch)
        end

        love.graphics.rectangle("fill", segmentX, segmentY, segmentWidth, 12, 3, 3)
    end

    return y + 58
end

function clockPanel.draw(clocks, x, y, width, height)
    primitives.panel(x, y, width, height)
    primitives.label("Clocks", x + 18, y + 16, theme.fonts.row, theme.colors.accent)

    local clockY = y + 58
    for _, clock in ipairs(clocks) do
        clockY = drawClock(clock, x + 18, clockY, width - 36)
    end
end

return clockPanel
