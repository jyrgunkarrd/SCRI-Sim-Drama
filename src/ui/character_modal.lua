local animator = require("src.animation.animator")
local bonusBadge = require("src.ui.bonus_badge")
local layout = require("src.ui.layout")
local modalWindow = require("src.ui.modal_window")
local primitives = require("src.ui.primitives")
local sfx = require("src.audio.sfx")
local template = require("src.text.template")
local theme = require("src.ui.theme")

local characterModal = {}

characterModal.tabs = {
    "Histories",
    "Temperament",
    "Estate",
    "Relationships",
    "Family",
    "Goals",
}

function characterModal.defaultState()
    return {
        activeTab = characterModal.tabs[1],
        fullArtIntro = animator.newTween({
            duration = 0.18,
            easing = "outCubic",
        }),
        hoveredTab = nil,
    }
end

local function getTabRects(windowRect)
    local rects = {}
    local x = windowRect.x + 24
    local y = windowRect.y + 78
    local gap = 8
    local height = 32

    for _, tab in ipairs(characterModal.tabs) do
        local width = theme.fonts.small:getWidth(tab) + 22
        table.insert(rects, {
            label = tab,
            x = x,
            y = y,
            width = width,
            height = height,
        })
        x = x + width + gap
    end

    return rects
end

local function drawTabs(windowRect, state)
    for _, tabRect in ipairs(getTabRects(windowRect)) do
        local active = tabRect.label == state.activeTab
        local hovered = tabRect.label == state.hoveredTab

        primitives.setColor(active and theme.colors.accent or hovered and theme.colors.panelHover or theme.colors.rail, active and 1 or 0.88)
        love.graphics.rectangle("fill", tabRect.x, tabRect.y, tabRect.width, tabRect.height, 5, 5)
        primitives.setColor(active and theme.colors.accent or theme.colors.branch, 0.8)
        love.graphics.rectangle("line", tabRect.x, tabRect.y, tabRect.width, tabRect.height, 5, 5)
        primitives.label(
            tabRect.label,
            tabRect.x + 11,
            tabRect.y + (tabRect.height - theme.fonts.small:getHeight()) / 2,
            theme.fonts.small,
            active and theme.colors.background or theme.colors.text
        )
    end
end

local getBonusRows

local function drawContentArea(character, windowRect, state)
    local x = windowRect.x + 24
    local y = windowRect.y + 128
    local width = windowRect.width - 48
    local height = windowRect.height - 152

    primitives.setColor(theme.colors.rail, 0.58)
    love.graphics.rectangle("fill", x, y, width, height, 6, 6)
    primitives.setColor(theme.colors.branch, 0.5)
    love.graphics.rectangle("line", x, y, width, height, 6, 6)

    if state.activeTab == "Histories" and character.root then
        local contentX = x + 20
        local contentY = y + 18
        local contentWidth = width - 40
        local description = template.format(character.root.desc, {
            character = character.name,
        })
        local descWidth = contentWidth - 32
        local _, wrappedLines = theme.fonts.small:getWrap(description, descWidth)
        local descHeight = #wrappedLines * theme.fonts.small:getHeight()
        local bonusRows = getBonusRows(character.root)
        local bonusHeight = #bonusRows > 0 and (#bonusRows * 26 + 16) or 0
        local blockHeight = 56 + descHeight + bonusHeight + 20

        primitives.setColor(theme.colors.background, 0.6)
        love.graphics.rectangle("fill", contentX, contentY, contentWidth, blockHeight, 6, 6)
        primitives.setColor(theme.colors.gold, 0.85)
        love.graphics.rectangle("line", contentX, contentY, contentWidth, blockHeight, 6, 6)

        primitives.label(character.root.name, contentX + 16, contentY + 14, theme.fonts.row, theme.colors.accent)
        love.graphics.setFont(theme.fonts.small)
        primitives.setColor(theme.colors.gold)
        love.graphics.printf(character.root.category or "", contentX + 16, contentY + 18, contentWidth - 32, "right")

        love.graphics.setFont(theme.fonts.small)
        primitives.setColor(theme.colors.text)
        love.graphics.printf(description, contentX + 16, contentY + 56, contentWidth - 32, "left")

        local bonusY = contentY + 56 + descHeight + 18
        for _, bonus in ipairs(bonusRows) do
            local labelX = contentX + 16
            local labelText = bonus.label
            local triangleX = labelX + theme.fonts.small:getWidth(labelText) + 12

            primitives.setColor(theme.colors.mutedText)
            love.graphics.print(labelText, labelX, bonusY - 4)
            bonusBadge.drawTriangles(bonus.value, triangleX, bonusY)
            bonusY = bonusY + 26
        end
    end
end

function getBonusRows(root)
    local rows = {}

    for _, bonusSet in ipairs(root.mbonus or {}) do
        for label, value in pairs(bonusSet) do
            table.insert(rows, {
                label = label,
                value = value,
            })
        end
    end

    table.sort(rows, function(a, b)
        return a.label < b.label
    end)

    return rows
end

local function drawFullArt(character, windowRect, state)
    local fullArt = primitives.image(character.fullArt)
    if not fullArt then
        return
    end

    local maxHeight = windowRect.height
    local availableWidth = windowRect.x - 52
    if availableWidth <= 0 then
        return
    end

    local baseScale = math.min(maxHeight / fullArt:getHeight(), availableWidth / fullArt:getWidth())
    local intro = animator.value(state.fullArtIntro)
    local animatedScale = baseScale * (0.985 + 0.015 * intro)
    local artWidth = fullArt:getWidth() * animatedScale
    local artHeight = fullArt:getHeight() * animatedScale
    local artX = windowRect.x - artWidth - 28
    local artY = windowRect.y + windowRect.height - artHeight

    artX = artX - 16 * (1 - intro)

    love.graphics.setColor(1, 1, 1, intro)
    love.graphics.draw(fullArt, artX, artY, 0, animatedScale, animatedScale)
end

function characterModal.draw(character, state)
    local windowRect = modalWindow.draw(character.name, 760, 430)
    state.windowRect = windowRect
    drawFullArt(character, windowRect, state)
    drawTabs(windowRect, state)
    drawContentArea(character, windowRect, state)
end

function characterModal.update(state, dt)
    animator.updateTween(state.fullArtIntro, dt)

    if not state.windowRect then
        return
    end

    local mx, my = love.mouse.getPosition()
    local hoveredTab = nil

    for _, tabRect in ipairs(getTabRects(state.windowRect)) do
        if layout.pointInRect(mx, my, tabRect) then
            hoveredTab = tabRect.label
            break
        end
    end

    if hoveredTab and hoveredTab ~= state.hoveredTab then
        sfx.play("ui_hover")
    end

    state.hoveredTab = hoveredTab
end

function characterModal.mousepressed(state, x, y, button)
    if button ~= 1 or not state.windowRect then
        return false
    end

    for _, tabRect in ipairs(getTabRects(state.windowRect)) do
        if layout.pointInRect(x, y, tabRect) then
            if state.activeTab ~= tabRect.label then
                sfx.play("ui_select")
            end
            state.activeTab = tabRect.label
            return true
        end
    end

    return false
end

function characterModal.layout()
    local width = 760
    local height = 430
    return {
        x = (love.graphics.getWidth() - width) / 2,
        y = (love.graphics.getHeight() - height) / 2,
        width = width,
        height = height,
    }
end

return characterModal
