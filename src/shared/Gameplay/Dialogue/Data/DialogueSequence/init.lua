--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueLine = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueLine)

local DialogueSequence = {}

type DialogueLine = DialogueLine.DialogueLine

export type DialogueSequence = {
	Id: string,
	Lines: { DialogueLine },
}

function DialogueSequence.new(id: string, lines: { DialogueLine }): DialogueSequence
	assert(#lines > 0, `Dialogue sequence {id} needs at least one line`)

	return table.freeze({
		Id = id,
		Lines = table.freeze(table.clone(lines)),
	})
end

return DialogueSequence
