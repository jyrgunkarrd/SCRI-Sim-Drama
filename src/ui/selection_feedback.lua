local animator = require("src.animation.animator")

local selectionFeedback = {}

function selectionFeedback.newState()
    return {
        pulse = nil,
    }
end

function selectionFeedback.trigger(state)
    state.pulse = animator.newTween({
        duration = 0.22,
        easing = "outCubic",
    })
end

function selectionFeedback.update(state, dt)
    animator.updateTween(state.pulse, dt)
end

function selectionFeedback.getPulse(state)
    if not state.pulse then
        return 0
    end

    return 1 - animator.value(state.pulse)
end

return selectionFeedback
