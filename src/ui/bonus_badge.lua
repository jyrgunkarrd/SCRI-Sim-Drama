local primitives = require("src.ui.primitives")
local theme = require("src.ui.theme")

local bonusBadge = {}

bonusBadge.triangleSize = 10
bonusBadge.triangleGap = 5

function bonusBadge.getWidth(value)
    local count = math.floor(math.abs(value or 0))
    if count == 0 then
        return 0
    end

    return count * bonusBadge.triangleSize + (count - 1) * bonusBadge.triangleGap
end

function bonusBadge.drawTriangles(value, x, y)
    local count = math.floor(math.abs(value or 0))
    local size = bonusBadge.triangleSize
    local gap = bonusBadge.triangleGap
    local height = size * 0.866
    local pointsUp = value > 0

    primitives.setColor(pointsUp and theme.colors.positive or theme.colors.negative)

    for index = 1, count do
        local triangleX = x + (index - 1) * (size + gap)

        if pointsUp then
            love.graphics.polygon(
                "fill",
                triangleX + size / 2, y,
                triangleX, y + height,
                triangleX + size, y + height
            )
        else
            love.graphics.polygon(
                "fill",
                triangleX, y,
                triangleX + size, y,
                triangleX + size / 2, y + height
            )
        end
    end
end

return bonusBadge
