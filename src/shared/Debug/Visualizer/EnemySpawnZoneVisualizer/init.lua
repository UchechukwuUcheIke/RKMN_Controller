--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)

type BoxSpecification = BoxSpecification.BoxSpecification
type EnemyPlacement = EnemyPlacement.EnemyPlacement
type EnemySpawnZoneDefinition = EnemySpawnZoneDefinition.EnemySpawnZoneDefinition

const TRANSPARENCY = 0.5
const PLACEMENT_MARKER_SIZE = Vector2.new(2, 2)

local function makeEdgeLine(xCoordinate: number): BoxSpecification
	return BoxSpecification.verticalLine(xCoordinate, BoxColors.EnemySpawnZone, TRANSPARENCY)
end

local function makePlacementMarker(placement: EnemyPlacement): BoxSpecification
	local center = Vector2.new(placement.Position.X, placement.Position.Y)

	return BoxSpecification.new(center, PLACEMENT_MARKER_SIZE, BoxColors.EnemySpawnZone, TRANSPARENCY)
end

return function(zones: { EnemySpawnZoneDefinition }): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, zone in zones do
		table.insert(boxSpecifications, makeEdgeLine(zone.MinXCoordinate))
		table.insert(boxSpecifications, makeEdgeLine(zone.MaxXCoordinate))
		for _, placement in zone.EnemyPlacements do
			table.insert(boxSpecifications, makePlacementMarker(placement))
		end
	end

	return boxSpecifications
end
