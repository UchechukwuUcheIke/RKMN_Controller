--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local TeamColors = require(DebugFolder.Data.TeamColors)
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

local function addSpecsFor(specs: { BoxSpecification }, hitbox: Hitbox): ()
	local color = TeamColors[hitbox.Team]

	if hasMoved(hitbox) then
		local swept = hitbox:GetSweptBounds()
		local boxSpec = BoxSpecification.new(swept.Center, swept.Size, color, SWEEP_TRANSPARENCY)
		table.insert(specs, boxSpec)
	end

	local boxSpec = BoxSpecification.new(hitbox:GetCenter(), hitbox.Size, color, BOX_TRANSPARENCY)
	table.insert(specs, boxSpec)
end

function HitboxVisualizer.Render(self: HitboxVisualizer): ()
	local specs: { BoxSpecification } = {}

	for _, hitbox in self._registry:GetEnabledHitboxes() do
		addSpecsFor(specs, hitbox)
	end

	self._pool:DrawBoxes(specs)
end

function HitboxVisualizer.Hide(self: HitboxVisualizer): ()
	self._pool:Clear()
end

function HitboxVisualizer.Destroy(self: HitboxVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return HitboxVisualizer
