local characterModal = require("src.ui.character_modal")
local sfx = require("src.audio.sfx")

local modalManager = {
    active = nil,
}

function modalManager.open(modalType, payload)
    local state = {}
    if modalType == "character" then
        state = characterModal.defaultState()
        state.windowRect = characterModal.layout()
    end

    modalManager.active = {
        type = modalType,
        payload = payload,
        state = state,
    }
    sfx.play("modal_open")
end

function modalManager.close()
    modalManager.active = nil
end

function modalManager.isOpen()
    return modalManager.active ~= nil
end

function modalManager.update(dt)
    if not modalManager.active then
        return
    end

    if modalManager.active.type == "character" then
        characterModal.update(modalManager.active.state, dt)
    end
end

function modalManager.draw()
    if not modalManager.active then
        return
    end

    if modalManager.active.type == "character" then
        characterModal.draw(modalManager.active.payload, modalManager.active.state)
    end
end

function modalManager.mousepressed(x, y, button)
    if not modalManager.active then
        return false
    end

    if button == 2 then
        modalManager.close()
        return true
    end

    if modalManager.active.type == "character" then
        characterModal.mousepressed(modalManager.active.state, x, y, button)
    end

    return true
end

return modalManager
