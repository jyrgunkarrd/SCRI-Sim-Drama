local primitives = require("src.ui.primitives")
local layout = require("src.ui.layout")
local sfx = require("src.audio.sfx")
local theme = require("src.ui.theme")

local characterPanel = {
    hoveredSlot = nil,
}

local function drawPortraitFrame(x, y, size, color)
    primitives.setColor(color or { 1, 1, 1 })
    love.graphics.rectangle("line", x, y, size, size, 6, 6)
end

local function drawPortraitSlot(character, x, y, width, height, hoverEnabled, selected, pulse)
    local mx, my = love.mouse.getPosition()
    local hovered = hoverEnabled and character.name ~= "-" and layout.pointInRect(mx, my, {
        x = x,
        y = y,
        width = width,
        height = height,
    })

    primitives.setColor(hovered and theme.colors.panelHover or theme.colors.rail, hovered and 1 or 0.82)
    love.graphics.rectangle("fill", x, y, width, height, 8, 8)
    primitives.setColor(selected and theme.colors.selection or theme.colors.branch, selected and 1 or 0.68)
    love.graphics.rectangle("line", x, y, width, height, 8, 8)

    local portraitSize = height - 28
    local portraitScale = selected and (1 + 0.04 * pulse) or 1
    local portraitDrawSize = portraitSize * portraitScale
    local portraitX = x + 14 + (portraitSize - portraitDrawSize) / 2
    local portraitY = y + 14 + (portraitSize - portraitDrawSize) / 2

    primitives.setColor(theme.colors.background, 0.92)
    love.graphics.rectangle("fill", portraitX, portraitY, portraitDrawSize, portraitDrawSize, 6, 6)

    local portrait = primitives.image(character.portrait)
    if portrait then
        local scale = math.max(portraitDrawSize / portrait:getWidth(), portraitDrawSize / portrait:getHeight())
        local imageWidth = portrait:getWidth() * scale
        local imageHeight = portrait:getHeight() * scale
        local imageX = portraitX + (portraitDrawSize - imageWidth) / 2
        local imageY = portraitY + (portraitDrawSize - imageHeight) / 2

        love.graphics.stencil(function()
            love.graphics.rectangle("fill", portraitX, portraitY, portraitDrawSize, portraitDrawSize, 6, 6)
        end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(portrait, imageX, imageY, 0, scale, scale)
        love.graphics.setStencilTest()
    else
        local initial = character.name:sub(1, 1)
        love.graphics.setFont(theme.fonts.title)
        primitives.setColor(selected and theme.colors.selection or theme.colors.accent)
        love.graphics.printf(initial, portraitX, portraitY + (portraitDrawSize - theme.fonts.title:getHeight()) / 2, portraitDrawSize, "center")
    end

    drawPortraitFrame(portraitX, portraitY, portraitDrawSize, selected and theme.colors.selection or { 1, 1, 1 })

    local textX = x + 14 + portraitSize + 14
    local textWidth = width - portraitSize - 42
    love.graphics.setFont(theme.fonts.row)
    primitives.setColor(theme.colors.text)
    love.graphics.printf(character.name, textX, y + 18, textWidth, "left")
    love.graphics.setFont(theme.fonts.small)
    primitives.setColor(theme.colors.mutedText)
    love.graphics.printf(character.scene, textX, y + 48, textWidth, "left")
end

function characterPanel.draw(characters, x, y, width, height, hoverEnabled, selectedCharacterKey, selectionPulse)
    primitives.panel(x, y, width, height)

    local slotGap = 12
    local slotY = y + 44
    local slotHeight = height - 62
    local slotWidth = (width - 36 - slotGap * 4) / 5

    for index = 1, 5 do
        local slotX = x + 18 + (index - 1) * (slotWidth + slotGap)
        local character = characters[index] or { name = "-", scene = "", status = "" }
        love.graphics.setFont(theme.fonts.small)
        primitives.setColor(theme.colors.accent)
        love.graphics.printf(character.status, slotX, y + 16, slotWidth, "center")
        local selected = character.key and character.key == selectedCharacterKey
        drawPortraitSlot(character, slotX, slotY, slotWidth, slotHeight, hoverEnabled, selected, selectionPulse or 0)
    end
end

function characterPanel.update(characters, x, y, width, height)
    local slotGap = 12
    local slotY = y + 44
    local slotHeight = height - 62
    local slotWidth = (width - 36 - slotGap * 4) / 5
    local mx, my = love.mouse.getPosition()
    local hoveredSlot = nil

    for index = 1, 5 do
        local character = characters[index]
        local slotX = x + 18 + (index - 1) * (slotWidth + slotGap)
        local slotRect = {
            x = slotX,
            y = slotY,
            width = slotWidth,
            height = slotHeight,
        }

        if character and layout.pointInRect(mx, my, slotRect) then
            hoveredSlot = character
            break
        end
    end

    if hoveredSlot and hoveredSlot ~= characterPanel.hoveredSlot then
        sfx.play("ui_hover")
    end

    characterPanel.hoveredSlot = hoveredSlot
end

function characterPanel.mousepressed(characters, x, y, width, height, mouseX, mouseY, button)
    if button ~= 1 and button ~= 2 then
        return nil
    end

    local slotGap = 12
    local slotY = y + 44
    local slotHeight = height - 62
    local slotWidth = (width - 36 - slotGap * 4) / 5

    for index = 1, 5 do
        local character = characters[index]
        local slotX = x + 18 + (index - 1) * (slotWidth + slotGap)
        local slotRect = {
            x = slotX,
            y = slotY,
            width = slotWidth,
            height = slotHeight,
        }

        if character and layout.pointInRect(mouseX, mouseY, slotRect) then
            if button == 1 then
                return {
                    type = "select_character",
                    characterKey = character.key,
                }
            end

            return {
                type = "open_character_modal",
                character = character,
            }
        end
    end

    return nil
end

return characterPanel
