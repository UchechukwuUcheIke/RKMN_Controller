--!strict
local DebugFolder = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type EnemyPlacement = EnemyPlacement.EnemyPlacement
type EnemySpawnZoneDefinition = EnemySpawnZoneDefinition.EnemySpawnZoneDefinition

local EnemySpawnZoneVisualizer = {}
EnemySpawnZoneVisualizer.__index = EnemySpawnZoneVisualizer

const TRANSPARENCY = 0.5
const EDGE_WIDTH = 0.2
const EDGE_HEIGHT = 500
const PLACEMENT_MARKER_SIZE = Vector2.new(2, 2)

type EnemySpawnZoneVisualizerData = {
	_pool: BoxAdornmentPool,
	_zones: { EnemySpawnZoneDefinition },
}

type EnemySpawnZoneVisualizerPrototype = typeof(EnemySpawnZoneVisualizer)

export type EnemySpawnZoneVisualizer = typeof(setmetatable(
	{} :: EnemySpawnZoneVisualizerData,
	{} :: EnemySpawnZoneVisualizerPrototype
))

local function makeEdgeLine(xCoordinate: number): BoxSpecification
	local center = Vector2.new(xCoordinate, 0)
	local size = Vector2.new(EDGE_WIDTH, EDGE_HEIGHT)

	return BoxSpecification.new(center, size, BoxColors.EnemySpawnZone, TRANSPARENCY)
end

local function makePlacementMarker(placement: EnemyPlacement): BoxSpecification
	local center = Vector2.new(placement.Position.X, placement.Position.Y)

	return BoxSpecification.new(center, PLACEMENT_MARKER_SIZE, BoxColors.EnemySpawnZone, TRANSPARENCY)
end

function EnemySpawnZoneVisualizer.new(world: WorldRoot, zones: { EnemySpawnZoneDefinition }): EnemySpawnZoneVisualizer
	local data: EnemySpawnZoneVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "EnemySpawnZoneVisualizerFolder"),
		_zones = zones,
	}

	return setmetatable(data, EnemySpawnZoneVisualizer)
end

function EnemySpawnZoneVisualizer.Render(self: EnemySpawnZoneVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}

	for _, zone in self._zones do
		table.insert(boxSpecifications, makeEdgeLine(zone.MinXCoordinate))
		table.insert(boxSpecifications, makeEdgeLine(zone.MaxXCoordinate))
		for _, placement in zone.EnemyPlacements do
			table.insert(boxSpecifications, makePlacementMarker(placement))
		end
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function EnemySpawnZoneVisualizer.Hide(self: EnemySpawnZoneVisualizer): ()
	self._pool:Clear()
end

function EnemySpawnZoneVisualizer.Destroy(self: EnemySpawnZoneVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return EnemySpawnZoneVisualizer
