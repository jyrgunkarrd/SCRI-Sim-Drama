local random = {}
random.__index = random

function random.new(seed)
    local instance = setmetatable({}, random)

    if love and love.math and love.math.newRandomGenerator then
        instance.generator = love.math.newRandomGenerator(seed or os.time())
    else
        math.randomseed(seed or os.time())
    end

    return instance
end

function random:integer(min, max)
    if self.generator then
        return self.generator:random(min, max)
    end

    return math.random(min, max)
end

function random:pick(values)
    if not values or #values == 0 then
        return nil
    end

    return values[self:integer(1, #values)]
end

return random
