-- main.lua is only meant for systems glue. Keep actual game logic in modules.
local audio = require("src.audio.audio")
local controls = require("src.input.controls")
local gameState = require("src.game.game_state")
local ui = require("src.ui.ui")

local state = nil

function love.load()
    audio.load()
    state = gameState.load()
    ui.load(state)
end

function love.update(dt)
    audio.update(dt)
    ui.update(dt)
end

function love.keypressed(key, scancode, isrepeat)
    controls.keypressed(key, scancode, isrepeat)
end

function love.mousepressed(x, y, button)
    ui.mousepressed(x, y, button)
end

function love.wheelmoved(x, y)
    ui.wheelmoved(x, y)
end

function love.draw()
    ui.draw()
end
