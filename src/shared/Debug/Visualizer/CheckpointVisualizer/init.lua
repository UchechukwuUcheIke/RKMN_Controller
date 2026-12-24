--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)

type BoxSpecification = BoxSpecification.BoxSpecification
type Checkpoint = Checkpoint.Checkpoint

const TRANSPARENCY = 0.5
const RESPAWN_MARKER_SIZE = Vector2.new(2, 5)

local function makeRespawnMarker(checkpoint: Checkpoint): BoxSpecification
	local center = Vector2.new(checkpoint.RespawnPosition.X, checkpoint.RespawnPosition.Y)

	return BoxSpecification.new(center, RESPAWN_MARKER_SIZE, BoxColors.Checkpoint, TRANSPARENCY)
end

return function(checkpoints: { Checkpoint }): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, checkpoint in checkpoints do
		local line = BoxSpecification.verticalLine(checkpoint.xCoordinate, BoxColors.Checkpoint, TRANSPARENCY)
		table.insert(boxSpecifications, line)
		table.insert(boxSpecifications, makeRespawnMarker(checkpoint))
	end

	return boxSpecifications
end
