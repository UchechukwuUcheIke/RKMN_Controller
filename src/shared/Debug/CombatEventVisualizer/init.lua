--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local CombatRecorder = require(DebugFolder.CombatRecorder)
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type CombatRecorder = CombatRecorder.CombatRecorder
type RecordedHit = CombatRecorder.RecordedHit
type RecordedDespawn = CombatRecorder.RecordedDespawn

const FRESH_TRANSPARENCY = 0.2
const FADED_TRANSPARENCY = 1
const SWEEP_TRANSPARENCY_SCALE = 0.5

local CombatEventVisualizer = {}
CombatEventVisualizer.__index = CombatEventVisualizer

type CombatEventVisualizerData = {
	_pool: BoxAdornmentPool,
	_recorder: CombatRecorder,
}

type CombatEventVisualizerPrototype = typeof(CombatEventVisualizer)

export type CombatEventVisualizer = typeof(setmetatable(
	{} :: CombatEventVisualizerData,
	{} :: CombatEventVisualizerPrototype
))

function CombatEventVisualizer.new(world: WorldRoot, recorder: CombatRecorder): CombatEventVisualizer
	local data: CombatEventVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "CombatEventVisualizerFolder"),
		_recorder = recorder,
	}

	return setmetatable(data, CombatEventVisualizer)
end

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

function CombatEventVisualizer.Render(self: CombatEventVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}
	local lingerSeconds = self._recorder:GetLingerSeconds()

	for _, recordedHit in self._recorder:GetHits() do
		addHitBoxSpecifications(boxSpecifications, recordedHit, lingerSeconds)
	end

	for _, despawn in self._recorder:GetDespawns() do
		addDespawnBoxSpecification(boxSpecifications, despawn, lingerSeconds)
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function CombatEventVisualizer.Hide(self: CombatEventVisualizer): ()
	self._pool:Clear()
end

function CombatEventVisualizer.Destroy(self: CombatEventVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return CombatEventVisualizer
