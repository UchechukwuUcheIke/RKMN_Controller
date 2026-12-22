--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local PartBounds = require(ReplicatedStorage.Gameplay.Respawn.PartBounds)

type Bounds = Bounds.Bounds

local TAG = "KillZone"

local KillZoneBuilder = {}

-- A kill zone is only a marker: movement and shots must pass through it, and the player must not see it.
local function makeMarker(instance: Instance): ()
	if not instance:IsA("BasePart") then
		warn(`{instance:GetFullName()} is tagged {TAG} but is not a part, so it is ignored`)
		return
	end

	instance.Anchored = true
	instance.CanCollide = false
	instance.CanQuery = false
	instance.CanTouch = false
	instance.Transparency = 1
end

local function getKillZoneBounds(): { Bounds }
	local killZoneBounds: { Bounds } = {}
	for _, instance in CollectionService:GetTagged(TAG) do
		if instance:IsA("BasePart") and instance:IsDescendantOf(workspace) then
			table.insert(killZoneBounds, PartBounds.calculateFromPart(instance))
		end
	end

	return killZoneBounds
end

-- Prepares every tagged part, including ones that appear later, and returns the way to look them up.
function KillZoneBuilder.Build(): () -> { Bounds }
	CollectionService:GetInstanceAddedSignal(TAG):Connect(makeMarker)
	for _, instance in CollectionService:GetTagged(TAG) do
		makeMarker(instance)
	end

	return getKillZoneBounds
end

return KillZoneBuilder
