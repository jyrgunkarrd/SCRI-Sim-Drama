local methodHighlights = {}

local function markAncestor(highlights, label)
    highlights[label] = highlights[label] or {}
    highlights[label].inherited = true
end

local function markDirect(highlights, label, value)
    highlights[label] = highlights[label] or {}
    highlights[label].direct = true
    highlights[label].value = value
end

local function walk(nodes, bonuses, highlights, ancestors)
    for _, node in ipairs(nodes) do
        local value = bonuses[node.label]

        if value then
            markDirect(highlights, node.label, value)

            for _, ancestor in ipairs(ancestors) do
                markAncestor(highlights, ancestor.label)
            end
        end

        if node.children then
            local childAncestors = {}
            for index, ancestor in ipairs(ancestors) do
                childAncestors[index] = ancestor
            end
            table.insert(childAncestors, node)
            walk(node.children, bonuses, highlights, childAncestors)
        end
    end
end

function methodHighlights.fromBonuses(nodes, bonuses)
    local highlights = {}
    walk(nodes, bonuses or {}, highlights, {})
    return highlights
end

return methodHighlights
