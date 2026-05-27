local bonusBadge = require("src.ui.bonus_badge")
local layout = require("src.ui.layout")
local sfx = require("src.audio.sfx")
local theme = require("src.ui.theme")

local tree = {}
tree.__index = tree

local function hasChildren(node)
    return node.children and #node.children > 0
end

local function copyNodes(nodes)
    local copied = {}

    for index, node in ipairs(nodes) do
        copied[index] = {
            label = node.label,
            expanded = false,
            children = node.children and copyNodes(node.children) or nil,
        }
    end

    return copied
end

function tree.new(nodes)
    return setmetatable({
        nodes = copyNodes(nodes),
        rows = {},
        hoveredNode = nil,
        scrollY = 0,
        contentHeight = 0,
    }, tree)
end

local function drawToggle(x, y, expanded)
    local size = theme.spacing.toggleSize
    local centerY = y + theme.spacing.rowHeight / 2

    love.graphics.setColor(theme.colors.accent)
    love.graphics.rectangle("line", x, centerY - size / 2, size, size, 3, 3)

    love.graphics.line(x + 4, centerY, x + size - 4, centerY)
    if not expanded then
        love.graphics.line(x + size / 2, centerY - size / 2 + 4, x + size / 2, centerY + size / 2 - 4)
    end
end

local function drawRow(self, node, depth, y, hoverEnabled, highlights)
    local spacing = theme.spacing
    local railInnerX = spacing.railX + spacing.railPadding
    local x = railInnerX + depth * spacing.indent
    local width = spacing.railWidth - spacing.railPadding * 2 - depth * spacing.indent
    local rect = {
        x = x,
        y = y,
        width = width,
        height = spacing.rowHeight,
    }

    table.insert(self.rows, {
        node = node,
        rect = rect,
    })

    local mx, my = love.mouse.getPosition()
    local hovered = hoverEnabled and layout.pointInRect(mx, my, rect)

    love.graphics.setColor(hovered and theme.colors.panelHover or theme.colors.panel)
    love.graphics.rectangle("fill", rect.x, rect.y, rect.width, rect.height, 6, 6)

    local highlight = highlights and highlights[node.label]
    if highlight then
        love.graphics.setColor(theme.colors.selection)
        love.graphics.rectangle("line", rect.x, rect.y, rect.width, rect.height, 6, 6)
    end

    if depth > 0 then
        love.graphics.setColor(theme.colors.branch)
        love.graphics.line(railInnerX + (depth - 1) * spacing.indent + 9, y + spacing.rowHeight / 2, x - 12, y + spacing.rowHeight / 2)
    end

    if hasChildren(node) then
        drawToggle(x + 12, y, node.expanded)
    end

    local font = depth == 0 and theme.fonts.title or theme.fonts.row
    love.graphics.setFont(font)
    love.graphics.setColor(depth < 2 and theme.colors.text or theme.colors.mutedText)
    love.graphics.printf(node.label, x + 44, y + (spacing.rowHeight - font:getHeight()) / 2, width - 56, "left")

    if highlight and highlight.direct and highlight.value ~= 0 then
        local labelWidth = math.min(font:getWidth(node.label), width - 56)
        local triangleX = x + 44 + labelWidth + 12
        local triangleY = y + (spacing.rowHeight - bonusBadge.triangleSize * 0.866) / 2
        bonusBadge.drawTriangles(highlight.value, triangleX, triangleY)
    end

    return y + spacing.rowHeight + spacing.rowGap
end

local function drawNodes(self, nodes, depth, y, hoverEnabled, highlights)
    for _, node in ipairs(nodes) do
        y = drawRow(self, node, depth, y, hoverEnabled, highlights)

        if hasChildren(node) and node.expanded then
            y = drawNodes(self, node.children, depth + 1, y, hoverEnabled, highlights)
        end
    end

    return y
end

local function applyHighlightExpansion(nodes, highlights)
    if not highlights then
        return
    end

    for _, node in ipairs(nodes) do
        if highlights[node.label] and highlights[node.label].inherited then
            node.expanded = true
        end

        if node.children then
            applyHighlightExpansion(node.children, highlights)
        end
    end
end

function tree.draw(self, hoverEnabled, highlights)
    self.rows = {}
    applyHighlightExpansion(self.nodes, highlights)

    local spacing = theme.spacing
    local railHeight = love.graphics.getHeight() - spacing.railY * 2
    local headerHeight = 56
    love.graphics.setColor(theme.colors.rail)
    love.graphics.rectangle("fill", spacing.railX, spacing.railY, spacing.railWidth, railHeight, 8, 8)

    local title = "Methods"
    love.graphics.setFont(theme.fonts.small)
    love.graphics.setColor(theme.colors.accent)
    love.graphics.print(title, spacing.railX + spacing.railPadding, spacing.railY + 18)

    local titleWidth = theme.fonts.small:getWidth(title)
    local titleHeight = theme.fonts.small:getHeight()
    local dividerX = spacing.railX + spacing.railPadding + titleWidth + 12
    local dividerRight = spacing.railX + spacing.railWidth - spacing.railPadding
    local dividerWidth = math.max(0, dividerRight - dividerX)

    love.graphics.setColor(theme.colors.accent)
    love.graphics.rectangle("fill", dividerX, spacing.railY + 18, dividerWidth, titleHeight)

    love.graphics.setScissor(spacing.railX, spacing.railY + headerHeight, spacing.railWidth, railHeight - headerHeight)

    local startY = spacing.railY + headerHeight - self.scrollY
    local endY = drawNodes(self, self.nodes, 0, startY, hoverEnabled, highlights)
    self.contentHeight = endY - startY

    love.graphics.setScissor()
end

function tree.update(self, _dt)
    local mx, my = love.mouse.getPosition()
    local hoveredNode = nil

    for _, row in ipairs(self.rows) do
        if layout.pointInRect(mx, my, row.rect) then
            hoveredNode = row.node
            break
        end
    end

    if hoveredNode and hoveredNode ~= self.hoveredNode then
        sfx.play("ui_hover")
    end

    self.hoveredNode = hoveredNode
end

function tree.mousepressed(self, x, y, button)
    if button ~= 1 then
        return
    end

    local spacing = theme.spacing
    local railRect = {
        x = spacing.railX,
        y = spacing.railY,
        width = spacing.railWidth,
        height = love.graphics.getHeight() - spacing.railY * 2,
    }

    if not layout.pointInRect(x, y, railRect) then
        return
    end

    for _, row in ipairs(self.rows) do
        if layout.pointInRect(x, y, row.rect) and hasChildren(row.node) then
            row.node.expanded = not row.node.expanded
            sfx.play("ui_select")
            return
        end
    end
end

function tree.wheelmoved(self, _, y)
    local visibleHeight = love.graphics.getHeight() - theme.spacing.railY * 2 - 56
    local maxScroll = math.max(0, self.contentHeight - visibleHeight)

    self.scrollY = math.max(0, math.min(maxScroll, self.scrollY - y * 48))
end

return tree
