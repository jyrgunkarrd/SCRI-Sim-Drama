local easing = {}

function easing.linear(t)
    return t
end

function easing.outCubic(t)
    local inverse = 1 - t
    return 1 - inverse * inverse * inverse
end

function easing.inOutCubic(t)
    if t < 0.5 then
        return 4 * t * t * t
    end

    local value = -2 * t + 2
    return 1 - value * value * value / 2
end

function easing.get(name)
    return easing[name] or easing.linear
end

return easing
