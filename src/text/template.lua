local template = {}

function template.format(text, context)
    local formatted = (text or ""):gsub("{([%w_]+)}", function(key)
        local value = context[key]
        if value == nil then
            return "{" .. key .. "}"
        end

        return tostring(value)
    end)

    return formatted
end

return template
