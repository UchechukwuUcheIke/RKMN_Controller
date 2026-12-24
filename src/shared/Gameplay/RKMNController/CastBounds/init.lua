--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)

local CastBounds = {}

const RAYCAST_THICKNESS = 0.5

export type CastBounds = Bounds.Bounds

local function flattenVector3(vector: Vector3): Vector2
	return Vector2.new(vector.X, vector.Y)
end

local function absolute(vector: Vector3): Vector3
	return Vector3.new(math.abs(vector.X), math.abs(vector.Y), math.abs(vector.Z))
end

local function worldSizeOf(origin: CFrame, size: Vector3): Vector3
	return absolute(origin.RightVector) * size.X
		+ absolute(origin.UpVector) * size.Y
		+ absolute(origin.LookVector) * size.Z
end

function CastBounds.fromRaycast(origin: Vector3, direction: Vector3): CastBounds
	local newOrigin = flattenVector3(origin)
	local newDestination = flattenVector3(origin + direction)
	local line = Bounds.fromSweep(newOrigin, newDestination, Vector2.zero)

	return Bounds.new(line.Center, line.Size:Max(Vector2.new(RAYCAST_THICKNESS, RAYCAST_THICKNESS)))
end

function CastBounds.fromBlockcast(origin: CFrame, size: Vector3, direction: Vector3): CastBounds
	local fromPosition = flattenVector3(origin.Position)
	local toPosition = flattenVector3(origin.Position + direction)
	local sweepSize = flattenVector3(worldSizeOf(origin, size))

	return Bounds.fromSweep(fromPosition, toPosition, sweepSize)
end

table.freeze(CastBounds)

return CastBounds
