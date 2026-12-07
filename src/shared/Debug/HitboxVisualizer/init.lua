--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local Hitbox = require(ReplicatedStorage.Gameplay.Combat.Hitbox.Hitbox)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type Hitbox = Hitbox.Hitbox
type HitboxRegistry = HitboxRegistry.HitboxRegistry

local HitboxVisualizer = {}
HitboxVisualizer.__index = HitboxVisualizer

const BOX_TRANSPARENCY = 0.35
const SWEEP_TRANSPARENCY = 0.8

type HitboxVisualizerData = {
	_pool: BoxAdornmentPool,
	_registry: HitboxRegistry,
}

type HitboxVisualizerPrototype = typeof(HitboxVisualizer)

export type HitboxVisualizer = typeof(setmetatable(
	{} :: HitboxVisualizerData,
	{} :: HitboxVisualizerPrototype
))

function HitboxVisualizer.new(world: WorldRoot, registry: HitboxRegistry): HitboxVisualizer
	local data: HitboxVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "HitboxVisualizerFolder"),
		_registry = registry,
	}

	return setmetatable(data, HitboxVisualizer)
end

local function hasMoved(hitbox: Hitbox): boolean
	return hitbox:GetPreviousCenter() ~= hitbox:GetCenter()
end

local function addBoxSpecificationsFor(boxSpecifications: { BoxSpecification }, hitbox: Hitbox): ()
	if hasMoved(hitbox) then
		local swept = hitbox:GetSweptBounds()
		local sweptSpecification = BoxSpecification.new(swept.Center, swept.Size, BoxColors.Hitbox, SWEEP_TRANSPARENCY)
		table.insert(boxSpecifications, sweptSpecification)
	end

	local boxSpecification = BoxSpecification.new(hitbox:GetCenter(), hitbox.Size, BoxColors.Hitbox, BOX_TRANSPARENCY)
	table.insert(boxSpecifications, boxSpecification)
end

function HitboxVisualizer.Render(self: HitboxVisualizer): ()
	local boxSpecifications: { BoxSpecification } = {}

	for _, hitbox in self._registry:GetEnabledHitboxes() do
		addBoxSpecificationsFor(boxSpecifications, hitbox)
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function HitboxVisualizer.Hide(self: HitboxVisualizer): ()
	self._pool:Clear()
end

function HitboxVisualizer.Destroy(self: HitboxVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return HitboxVisualizer
