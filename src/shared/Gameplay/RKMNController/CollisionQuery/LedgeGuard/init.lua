--!strict
local LedgeGuard = {}
LedgeGuard.__index = LedgeGuard
LedgeGuard.ClassName = "LedgeGuard"

local RKMNControllerFolder = script.Parent.Parent
local SweepResolution = require(RKMNControllerFolder.SweepResolution)
local SurfaceHits = require(RKMNControllerFolder.SurfaceHits)
local GroundProbe = require(script.Parent.GroundProbe)

type SweepResolution = SweepResolution.SweepResolution
type GroundProbe = GroundProbe.GroundProbe

const LEDGE_BISECT_STEPS = 5
const MIN_LEDGE_CHECK_DISTANCE = 1e-4

type LedgeGuardData = {
	_isEnabled: boolean,
	_groundProbe: GroundProbe,
}

type LedgeGuardPrototype = typeof({__index = LedgeGuard})

export type LedgeGuard = typeof(setmetatable(
	{} :: LedgeGuardData,
	{} :: LedgeGuardPrototype))

function LedgeGuard.new(groundProbe: GroundProbe): LedgeGuard
	local data: LedgeGuardData = {
		_isEnabled = false,
		_groundProbe = groundProbe,
	}

	return setmetatable(data, LedgeGuard)
end

function LedgeGuard.SetEnabled(self: LedgeGuard, enabled: boolean): ()
	self._isEnabled = enabled
end

function LedgeGuard._isActive(self: LedgeGuard): boolean
	return self._isEnabled and self._groundProbe:IsCharacterGrounded()
end

function LedgeGuard._findFurthestWalkableFractionOfMovementDelta(self: LedgeGuard, movementDelta: Vector3): number
	local walkableFraction = 0
	local unwalkableFraction = 1

	for _ = 1, LEDGE_BISECT_STEPS do
		local midFraction = (walkableFraction + unwalkableFraction) / 2
		if self._groundProbe:HasWalkableGroundAtOffsetFromCharacter(movementDelta * midFraction) then
			walkableFraction = midFraction
		else
			unwalkableFraction = midFraction
		end
	end

	return walkableFraction
end

local function withLedgeHit(resolution: SweepResolution, clampedDelta: Vector3): SweepResolution
	local hits = resolution.SurfaceHits
	return SweepResolution.new(
		resolution.CastRecord,
		clampedDelta,
		SurfaceHits.new(hits.HitFloor, hits.HitWall, hits.HitCeiling, true)
	)
end

function LedgeGuard.ConstrainSweepResolutionToLedge(self: LedgeGuard, resolution: SweepResolution): SweepResolution
	if not self:_isActive() then
		return resolution
	end

	local safeDelta = resolution.SafeDelta
	local movementDelta = Vector3.new(safeDelta.X, 0, safeDelta.Z)

	local isMovementTooSmall = movementDelta.Magnitude < MIN_LEDGE_CHECK_DISTANCE 
	local isPlayerInAirAfterMovement = not self._groundProbe:HasWalkableGroundAtOffsetFromCharacter(movementDelta)
	if isMovementTooSmall or not isPlayerInAirAfterMovement then
		return resolution
	end

	local fraction = self:_findFurthestWalkableFractionOfMovementDelta(movementDelta)
	local clampedDelta = Vector3.new(safeDelta.X * fraction, safeDelta.Y, safeDelta.Z * fraction)
	return withLedgeHit(resolution, clampedDelta)
end

table.freeze(LedgeGuard)

return LedgeGuard
