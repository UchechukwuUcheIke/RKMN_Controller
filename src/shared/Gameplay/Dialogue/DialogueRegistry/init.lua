--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataFolder = ReplicatedStorage.Gameplay.Dialogue.Data
local DialogueLine = require(DataFolder.DialogueLine)
local DialogueSequence = require(DataFolder.DialogueSequence)

type DialogueSequence = DialogueSequence.DialogueSequence

local DialogueRegistry: { [string]: DialogueSequence } = {
	Test = DialogueSequence.new("Test", {
		DialogueLine.new("TestFirst", "Tester", "First test line.", "rbxassetid://122285439744207"),
		DialogueLine.new("TestSecond", "Tester", "Second test line.", "rbxassetid://125799063437606"),
	}),
}

return table.freeze(DialogueRegistry)
