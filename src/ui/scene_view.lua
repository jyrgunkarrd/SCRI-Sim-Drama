local characterPanel = require("src.ui.character_panel")
local clockPanel = require("src.ui.clock_panel")
local primitives = require("src.ui.primitives")
local sceneHeader = require("src.ui.scene_header")
local stakesPanel = require("src.ui.stakes_panel")
local theme = require("src.ui.theme")
local zoneBoard = require("src.ui.zone_board")

local sceneView = {}

local function getLayout()
    local spacing = theme.spacing
    local x = spacing.railX + spacing.railWidth + 28
    local y = spacing.railY
    local width = love.graphics.getWidth() - x - spacing.railX
    local height = love.graphics.getHeight() - spacing.railY * 2

    return x, y, width, height
end

function sceneView.update(scene)
    local x, y, width = getLayout()
    local pad = 24
    local characterPanelHeight = 158

    characterPanel.update(scene.centralCharacters, x + pad, y + pad, width - pad * 2, characterPanelHeight)
end

function sceneView.draw(scene, hoverEnabled, selectedCharacterKey, selectionPulse)
    local x, y, width, height = getLayout()

    primitives.panel(x, y, width, height)

    local pad = 24
    local characterPanelHeight = 158
    characterPanel.draw(
        scene.centralCharacters,
        x + pad,
        y + pad,
        width - pad * 2,
        characterPanelHeight,
        hoverEnabled,
        selectedCharacterKey,
        selectionPulse
    )

    local headerHeight = 116
    local headerX = x + pad
    local headerY = y + pad + characterPanelHeight + 18
    sceneHeader.draw(scene, headerX, headerY)

    local sideWidth = 390
    local gap = 22
    local boardX = x + pad
    local boardY = headerY + headerHeight
    local boardWidth = width - pad * 2 - sideWidth - gap
    local boardHeight = height - pad - boardY + y
    local sideX = boardX + boardWidth + gap

    zoneBoard.draw(scene.zones, boardX, boardY, boardWidth, boardHeight)

    local stakesHeight = 292
    stakesPanel.draw(scene.stakes, sideX, boardY, sideWidth, stakesHeight)

    local clocksY = boardY + stakesHeight + gap
    clockPanel.draw(scene.clocks, sideX, clocksY, sideWidth, boardHeight - stakesHeight - gap)
end

function sceneView.mousepressed(scene, mouseX, mouseY, button)
    local x, y, width = getLayout()
    local pad = 24
    local characterPanelHeight = 158

    return characterPanel.mousepressed(
        scene.centralCharacters,
        x + pad,
        y + pad,
        width - pad * 2,
        characterPanelHeight,
        mouseX,
        mouseY,
        button
    )
end

return sceneView
