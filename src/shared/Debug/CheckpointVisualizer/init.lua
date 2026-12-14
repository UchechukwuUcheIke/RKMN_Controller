--!strict
local DebugFolder = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type Checkpoint = Checkpoint.Checkpoint

local CheckpointVisualizer = {}
CheckpointVisualizer.__index = CheckpointVisualizer

const TRANSPARENCY = 0.5
const LINE_WIDTH = 0.2
const LINE_HEIGHT = 500
const RESPAWN_MARKER_SIZE = Vector2.new(2, 5)

type CheckpointVisualizerData = {
	_pool: BoxAdornmentPool,
	_checkpoints: { Checkpoint },
}

type CheckpointVisualizerPrototype = typeof(CheckpointVisualizer)

export type CheckpointVisualizer = typeof(setmetatable(
	{} :: CheckpointVisualizerData,
	{} :: CheckpointVisualizerPrototype
))

local function makeCheckpointLine(checkpoint: Checkpoint): BoxSpecification
	local center = Vector2.new(checkpoint.xCoordinate, 0)
	local size = Vector2.new(LINE_WIDTH, LINE_HEIGHT)

	return BoxSpecification.new(center, size, BoxColors.Checkpoint, TRANSPARENCY)
end

local function makeRespawnMarker(checkpoint: Checkpoint): BoxSpecification
	local center = Vector2.new(checkpoint.RespawnPosition.X, checkpoint.RespawnPosition.Y)

	return BoxSpecification.new(center, RESPAWN_MARKER_SIZE, BoxColors.Checkpoint, TRANSPARENCY)
end

function CheckpointVisualizer.new(world: WorldRoot, checkpoints: { Checkpoint }): CheckpointVisualizer
	local data: CheckpointVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "CheckpointVisualizerFolder"),
		_checkpoints = checkpoints,
	}

	return setmetatable(data, CheckpointVisualizer)
end

function CheckpointVisualizer.Render(self: CheckpointVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}

	for _, checkpoint in self._checkpoints do
		table.insert(boxSpecifications, makeCheckpointLine(checkpoint))
		table.insert(boxSpecifications, makeRespawnMarker(checkpoint))
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function CheckpointVisualizer.Hide(self: CheckpointVisualizer): ()
	self._pool:Clear()
end

function CheckpointVisualizer.Destroy(self: CheckpointVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return CheckpointVisualizer
