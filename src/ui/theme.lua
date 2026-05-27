local theme = {}

theme.colors = {
    background = { 0.08, 0.09, 0.11 },
    rail = { 0.10, 0.11, 0.13 },
    panel = { 0.12, 0.13, 0.15 },
    panelHover = { 0.17, 0.18, 0.21 },
    branch = { 0.29, 0.33, 0.39 },
    text = { 0.94, 0.92, 0.86 },
    mutedText = { 0.67, 0.69, 0.72 },
    accent = { 1.0, 0.486, 0.416 },
    gold = { 0.95, 0.72, 0.32 },
    positive = { 0.25, 1.0, 0.42 },
    negative = { 1.0, 0.48, 0.16 },
    selection = { 0.314, 0.984, 0.875 },
}

theme.spacing = {
    railX = 24,
    railY = 24,
    railWidth = 504,
    railPadding = 18,
    indent = 28,
    rowHeight = 38,
    rowGap = 7,
    toggleSize = 18,
}

function theme.load()
    theme.fonts = {
        title = love.graphics.newFont("assets/fonts/Furore.otf", 22),
        row = love.graphics.newFont("assets/fonts/Furore.otf", 18),
        small = love.graphics.newFont("assets/fonts/Furore.otf", 16),
    }

    love.graphics.setFont(theme.fonts.row)
    love.graphics.setBackgroundColor(theme.colors.background)
end

return theme
