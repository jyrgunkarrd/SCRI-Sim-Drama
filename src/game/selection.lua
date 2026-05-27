local selection = {}

function selection.selectCharacter(state, characterKey)
    state.selectedCharacterKey = characterKey
end

function selection.getSelectedCharacterKey(state)
    return state.selectedCharacterKey
end

function selection.isCharacterSelected(state, characterKey)
    return state.selectedCharacterKey == characterKey
end

return selection
