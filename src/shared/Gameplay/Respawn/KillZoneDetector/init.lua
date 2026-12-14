--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)

type Bounds = Bounds.Bounds

local KillZoneDetector = {}
KillZoneDetector.__index = KillZoneDetector

export type GetPlayerBounds = () -> Bounds
export type GetKillZoneBounds = () -> { Bounds }

type KillZoneDetectorData = {
	_getPlayerBounds: GetPlayerBounds,
	_getKillZoneBounds: GetKillZoneBounds,
}

type KillZoneDetectorPrototype = typeof(KillZoneDetector)

export type KillZoneDetector = typeof(setmetatable(
	{} :: KillZoneDetectorData,
	{} :: KillZoneDetectorPrototype
))

function KillZoneDetector.new(getPlayerBounds: GetPlayerBounds, getKillZoneBounds: GetKillZoneBounds): KillZoneDetector
	local data: KillZoneDetectorData = {
		_getPlayerBounds = getPlayerBounds,
		_getKillZoneBounds = getKillZoneBounds,
	}

	return setmetatable(data, KillZoneDetector)
end

function KillZoneDetector.IsPlayerInKillZone(self: KillZoneDetector): boolean
	local playerBounds = self._getPlayerBounds()
	for _, killZoneBounds in self._getKillZoneBounds() do
		if Bounds.overlaps(playerBounds, killZoneBounds) then
			return true
		end
	end

	return false
end

return KillZoneDetector
