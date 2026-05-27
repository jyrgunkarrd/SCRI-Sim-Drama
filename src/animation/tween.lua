local easing = require("src.animation.easing")

local tween = {}
tween.__index = tween

function tween.new(options)
    return setmetatable({
        duration = options.duration or 1,
        elapsed = options.elapsed or 0,
        easing = easing.get(options.easing),
    }, tween)
end

function tween:update(dt)
    self.elapsed = math.min(self.duration, self.elapsed + dt)
end

function tween:value()
    if self.duration <= 0 then
        return 1
    end

    return self.easing(math.min(1, self.elapsed / self.duration))
end

function tween:isFinished()
    return self.elapsed >= self.duration
end

function tween:reset()
    self.elapsed = 0
end

return tween
