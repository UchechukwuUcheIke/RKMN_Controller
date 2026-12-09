--!strict
local DebugFolder = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local DialogueTripwire = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueTripwire)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type DialogueTripwire = DialogueTripwire.DialogueTripwire

local TripwireVisualizer = {}
TripwireVisualizer.__index = TripwireVisualizer

const TRANSPARENCY = 0.5
const LINE_WIDTH = 0.2
const LINE_HEIGHT = 500

type TripwireVisualizerData = {
	_pool: BoxAdornmentPool,
	_tripwires: { DialogueTripwire },
}

type TripwireVisualizerPrototype = typeof(TripwireVisualizer)

export type TripwireVisualizer = typeof(setmetatable(
	{} :: TripwireVisualizerData,
	{} :: TripwireVisualizerPrototype
))

function TripwireVisualizer.new(world: WorldRoot, tripwires: { DialogueTripwire }): TripwireVisualizer
	local data: TripwireVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "TripwireVisualizerFolder"),
		_tripwires = tripwires,
	}

	return setmetatable(data, TripwireVisualizer)
end

function TripwireVisualizer.Render(self: TripwireVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}

	for _, tripwire in self._tripwires do
		local center = Vector2.new(tripwire.xCoordinate, 0)
		local size = Vector2.new(LINE_WIDTH, LINE_HEIGHT)
		table.insert(boxSpecifications, BoxSpecification.new(center, size, BoxColors.Tripwire, TRANSPARENCY))
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function TripwireVisualizer.Hide(self: TripwireVisualizer): ()
	self._pool:Clear()
end

function TripwireVisualizer.Destroy(self: TripwireVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return TripwireVisualizer
