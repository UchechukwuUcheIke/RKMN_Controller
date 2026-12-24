--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local DialogueTripwire = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueTripwire)

type BoxSpecification = BoxSpecification.BoxSpecification
type DialogueTripwire = DialogueTripwire.DialogueTripwire

const TRANSPARENCY = 0.5

return function(tripwires: { DialogueTripwire }): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, tripwire in tripwires do
		local line = BoxSpecification.verticalLine(tripwire.xCoordinate, BoxColors.Tripwire, TRANSPARENCY)
		table.insert(boxSpecifications, line)
	end

	return boxSpecifications
end
