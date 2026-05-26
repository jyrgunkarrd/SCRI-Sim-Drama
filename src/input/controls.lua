local controls = {}

function controls.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

return controls
