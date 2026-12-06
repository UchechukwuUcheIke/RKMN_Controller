--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local TeamColors = require(DebugFolder.Data.TeamColors)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

local HurtboxVisualizer = {}
HurtboxVisualizer.__index = HurtboxVisualizer

const TRANSPARENCY = 0.75

type HurtboxVisualizerData = {
	_pool: BoxAdornmentPool,
	_registry: HurtboxRegistry,
}

type HurtboxVisualizerPrototype = typeof(HurtboxVisualizer)

export type HurtboxVisualizer = typeof(setmetatable(
	{} :: HurtboxVisualizerData,
	{} :: HurtboxVisualizerPrototype
))

function HurtboxVisualizer.new(world: WorldRoot, registry: HurtboxRegistry): HurtboxVisualizer
	local data: HurtboxVisualizerData = {
		_pool = BoxAdornmentPool.new(world, "HurtboxVisualizerFolder"),
		_registry = registry,
	}

	return setmetatable(data, HurtboxVisualizer)
end

function HurtboxVisualizer.Render(self: HurtboxVisualizer): ()
	local specs: { BoxSpecification } = {}

	for _, hurtbox in self._registry:GetEnabledHurtboxes() do
		local bounds = hurtbox:GetBounds()
		local boxSpec = BoxSpecification.new(bounds.Center, bounds.Size, TeamColors[hurtbox.Team], TRANSPARENCY)
		table.insert(specs, boxSpec)
	end

	self._pool:DrawBoxes(specs)
end

function HurtboxVisualizer.Hide(self: HurtboxVisualizer): ()
	self._pool:Clear()
end

function HurtboxVisualizer.Destroy(self: HurtboxVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return HurtboxVisualizer
