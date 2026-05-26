-- main.lua is only meant for systems glue. Keep actual game logic in modules.
local controls = require("src.input.controls")

function love.load()
    love.graphics.setFont(love.graphics.newFont(48))
    love.graphics.setBackgroundColor(0.08, 0.09, 0.11)
end

function love.keypressed(key, scancode, isrepeat)
    controls.keypressed(key, scancode, isrepeat)
end

function love.draw()
    local text = "Hello World"
    local font = love.graphics.getFont()
    local x = (love.graphics.getWidth() - font:getWidth(text)) / 2
    local y = (love.graphics.getHeight() - font:getHeight()) / 2

    love.graphics.setColor(1, 1, 1)
    love.graphics.print(text, x, y)
end
