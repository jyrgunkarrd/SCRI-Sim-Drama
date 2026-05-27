local methoduix = require("data.methoduix")
local sceneDefinition = require("data.scenes.theater_negotiation")
local methodBonuses = require("src.game.method_bonuses")
local sceneResolver = require("src.scene.scene_resolver")
local selection = require("src.game.selection")
local methodHighlights = require("src.ui.method_highlights")
local modalManager = require("src.ui.modal_manager")
local sceneView = require("src.ui.scene_view")
local selectionFeedback = require("src.ui.selection_feedback")
local sfx = require("src.audio.sfx")
local theme = require("src.ui.theme")
local tree = require("src.ui.tree")

local ui = {}
local methodTree = nil
local currentScene = nil
local feedback = nil
local state = nil

function ui.load(gameState)
    state = gameState
    feedback = selectionFeedback.newState()
    theme.load()
    methodTree = tree.new(methoduix)
    currentScene = sceneResolver.resolve(sceneDefinition, {
        characters = state.characters,
    })
end

function ui.update(_dt)
    if modalManager.isOpen() then
        modalManager.update(_dt)
        return
    end

    selectionFeedback.update(feedback, _dt)
    sceneView.update(currentScene)
    methodTree:update(_dt)
end

function ui.draw()
    local hoverEnabled = not modalManager.isOpen()
    local selectedCharacterKey = selection.getSelectedCharacterKey(state)
    local selectionPulse = selectionFeedback.getPulse(feedback)
    local selectedCharacter = selectedCharacterKey and state.characters[selectedCharacterKey] or nil
    local bonuses = methodBonuses.fromCharacter(selectedCharacter)
    local highlights = methodHighlights.fromBonuses(methoduix, bonuses)

    sceneView.draw(currentScene, hoverEnabled, selectedCharacterKey, selectionPulse)
    methodTree:draw(hoverEnabled, highlights)
    modalManager.draw()
end

function ui.mousepressed(x, y, button)
    if modalManager.mousepressed(x, y, button) then
        return
    end

    local action = sceneView.mousepressed(currentScene, x, y, button)
    if action and action.type == "open_character_modal" then
        modalManager.open("character", action.character)
        return
    end

    if action and action.type == "select_character" then
        selection.selectCharacter(state, action.characterKey)
        selectionFeedback.trigger(feedback)
        sfx.play("ui_select")
        return
    end

    methodTree:mousepressed(x, y, button)
end

function ui.wheelmoved(x, y)
    methodTree:wheelmoved(x, y)
end

return ui
