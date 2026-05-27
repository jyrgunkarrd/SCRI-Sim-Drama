local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local stakesPanel = {}

function stakesPanel.draw(stakes, x, y, width, height)
    primitives.panel(x, y, width, height)
    primitives.label("Stakes", x + 18, y + 16, theme.fonts.row, theme.colors.accent)

    local stakeY = y + 54
    for _, stake in ipairs(stakes) do
        primitives.setColor(theme.colors.branch)
        love.graphics.rectangle("fill", x + 18, stakeY + 7, 8, 8)
        love.graphics.setFont(theme.fonts.small)
        primitives.setColor(theme.colors.text)
        love.graphics.printf(stake, x + 36, stakeY, width - 54, "left")
        stakeY = stakeY + 54
    end
end

return stakesPanel
