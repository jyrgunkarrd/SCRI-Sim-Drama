local tween = require("src.animation.tween")

local animator = {}

function animator.newTween(options)
    return tween.new(options)
end

function animator.updateTween(activeTween, dt)
    if activeTween then
        activeTween:update(dt)
    end
end

function animator.value(activeTween)
    if not activeTween then
        return 1
    end

    return activeTween:value()
end

return animator
