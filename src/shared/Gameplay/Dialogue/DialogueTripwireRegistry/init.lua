--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueTripwire = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueTripwire)

type DialogueTripwire = DialogueTripwire.DialogueTripwire

local DialogueTripwireRegistry: { DialogueTripwire } = {
	DialogueTripwire.new(20, "Test"),
}

return table.freeze(DialogueTripwireRegistry)
