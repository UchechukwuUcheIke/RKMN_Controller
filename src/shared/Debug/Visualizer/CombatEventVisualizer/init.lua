--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local CombatRecorder = require(DebugFolder.CombatRecorder)
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)

type BoxSpecification = BoxSpecification.BoxSpecification
type CombatRecorder = CombatRecorder.CombatRecorder
type RecordedHit = CombatRecorder.RecordedHit
type RecordedDespawn = CombatRecorder.RecordedDespawn

const FRESH_TRANSPARENCY = 0.2
const FADED_TRANSPARENCY = 1
const SWEEP_TRANSPARENCY_SCALE = 0.5

local function fadedTransparency(age: number, lingerSeconds: number): number
	local fadeFraction = math.clamp(age / lingerSeconds, 0, 1)
	return FRESH_TRANSPARENCY + (FADED_TRANSPARENCY - FRESH_TRANSPARENCY) * fadeFraction
end

local function addHitBoxSpecifications(
	boxSpecifications: { BoxSpecification },
	recordedHit: RecordedHit,
	lingerSeconds: number
): ()
	local hit = recordedHit.Hit
	local transparency = fadedTransparency(recordedHit.Age, lingerSeconds)

	local swept = Bounds.fromSweep(hit.HitboxFrom, hit.HitboxTo, hit.HitboxSize)
	local sweptTransparency = math.min(1, transparency + SWEEP_TRANSPARENCY_SCALE * (1 - transparency))
	table.insert(boxSpecifications, BoxSpecification.new(swept.Center, swept.Size, BoxColors.Hitbox, sweptTransparency))

	local contactCenter = DeliveredHit.GetContactCenter(hit)
	table.insert(boxSpecifications, BoxSpecification.new(contactCenter, hit.HitboxSize, BoxColors.Hitbox, transparency))
	table.insert(
		boxSpecifications,
		BoxSpecification.new(hit.HurtboxBounds.Center, hit.HurtboxBounds.Size, BoxColors.HitContact, transparency)
	)
end

local function addDespawnBoxSpecification(
	boxSpecifications: { BoxSpecification },
	despawn: RecordedDespawn,
	lingerSeconds: number
): ()
	local transparency = fadedTransparency(despawn.Age, lingerSeconds)
	table.insert(boxSpecifications, BoxSpecification.new(despawn.Center, despawn.Size, BoxColors.Despawn, transparency))
end

return function(recorder: CombatRecorder): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}
	local lingerSeconds = recorder:GetLingerSeconds()

	for _, recordedHit in recorder:GetHits() do
		addHitBoxSpecifications(boxSpecifications, recordedHit, lingerSeconds)
	end

	for _, despawn in recorder:GetDespawns() do
		addDespawnBoxSpecification(boxSpecifications, despawn, lingerSeconds)
	end

	return boxSpecifications
end
