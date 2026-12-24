--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local CameraZone = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZone)
local CameraZoneType = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZoneType)

type BoxSpecification = BoxSpecification.BoxSpecification
type CameraZone = CameraZone.CameraZone

const TRANSPARENCY = 0.85
const MAX_DRAWN_WIDTH = 10000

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

local function makeZoneBox(zone: CameraZone): BoxSpecification
	local bounds = zone.SpatialBounds
	local center = Vector2.new(bounds.Center.X, bounds.Center.Y)
	local size = Vector2.new(bounds.Size.X, bounds.Size.Y)

	return BoxSpecification.new(center, size, colorFor(zone), TRANSPARENCY)
end

return function(zones: { CameraZone }): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, zone in zones do
		if isDrawable(zone) then
			table.insert(boxSpecifications, makeZoneBox(zone))
		end
	end

	return boxSpecifications
end
