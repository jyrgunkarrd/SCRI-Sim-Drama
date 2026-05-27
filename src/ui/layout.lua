local layout = {}

function layout.pointInRect(px, py, rect)
    return px >= rect.x
        and px <= rect.x + rect.width
        and py >= rect.y
        and py <= rect.y + rect.height
end

return layout
