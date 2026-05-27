local fallbackHistoryFiles = {
    "data.history.charroots",
}

local function getHistoryFiles()
    if not love or not love.filesystem then
        return fallbackHistoryFiles
    end

    local files = {}
    for _, filename in ipairs(love.filesystem.getDirectoryItems("data/history")) do
        local moduleName = filename:match("^(.*)%.lua$")
        if moduleName then
            table.insert(files, "data.history." .. moduleName)
        end
    end

    table.sort(files)
    return files
end

local historyIndex = {}

for _, file in ipairs(getHistoryFiles()) do
    local histories = require(file)

    for id, history in pairs(histories) do
        historyIndex[id] = history
    end
end

return historyIndex
