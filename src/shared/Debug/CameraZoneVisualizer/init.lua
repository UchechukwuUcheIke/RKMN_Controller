--!strict
local DebugFolder = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local CameraZone = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZone)
local CameraZoneType = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZoneType)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type CameraZone = CameraZone.CameraZone

local CameraZoneVisualizer = {}
CameraZoneVisualizer.__index = CameraZoneVisualizer

const TRANSPARENCY = 0.85
const MAX_DRAWN_WIDTH = 10000

type CameraZoneVisualizerData = {
	_pool: BoxAdornmentPool,
	_zones: { CameraZone },
}

type CameraZoneVisualizerPrototype = typeof(CameraZoneVisualizer)

export type CameraZoneVisualizer = typeof(setmetatable(
	{} :: CameraZoneVisualizerData,
	{} :: CameraZoneVisualizerPrototype
))

function CameraZoneVisualizer.new(world: WorldRoot, zones: { CameraZone }): CameraZoneVisualizer
	local data: CameraZoneVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "CameraZoneVisualizerFolder"),
		_zones = zones,
	}

	return setmetatable(data, CameraZoneVisualizer)
end

local function colorFor(zone: CameraZone): Color3
	local isRail = zone.Type == CameraZoneType.Rail
	if isRail then
		return BoxColors.RailCameraZone
	end

	return BoxColors.LockedCameraZone
end

local function isDrawable(zone: CameraZone): boolean
	return zone.SpatialBounds.Size.X < MAX_DRAWN_WIDTH
end

function CameraZoneVisualizer.Render(self: CameraZoneVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}

	for _, zone in self._zones do
		if isDrawable(zone) then
			local bounds = zone.SpatialBounds
			local center = Vector2.new(bounds.Center.X, bounds.Center.Y)
			local size = Vector2.new(bounds.Size.X, bounds.Size.Y)
			table.insert(boxSpecifications, BoxSpecification.new(center, size, colorFor(zone), TRANSPARENCY))
		end
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function CameraZoneVisualizer.Hide(self: CameraZoneVisualizer): ()
	self._pool:Clear()
end

function CameraZoneVisualizer.Destroy(self: CameraZoneVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return CameraZoneVisualizer
