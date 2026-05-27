local sfxBus = {
    volume = 1,
    muted = false,
    cooldowns = {},
}

function sfxBus.update(dt)
    for id, remaining in pairs(sfxBus.cooldowns) do
        remaining = remaining - dt
        if remaining <= 0 then
            sfxBus.cooldowns[id] = nil
        else
            sfxBus.cooldowns[id] = remaining
        end
    end
end

function sfxBus.canPlay(id)
    return not sfxBus.muted and not sfxBus.cooldowns[id]
end

function sfxBus.markPlayed(id, cooldown)
    if cooldown and cooldown > 0 then
        sfxBus.cooldowns[id] = cooldown
    end
end

function sfxBus.getVolume(volume)
    if sfxBus.muted then
        return 0
    end

    return (volume or 1) * sfxBus.volume
end

return sfxBus
