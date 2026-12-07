--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local BoxAdornmentPool = require(DebugFolder.BoxAdornmentPool)
local BoxSpecification = require(DebugFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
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
	local boxSpecifications: { BoxSpecification } = {}

	for _, hurtbox in self._registry:GetEnabledHurtboxes() do
		local bounds = hurtbox:GetBounds()
		local boxSpecification = BoxSpecification.new(bounds.Center, bounds.Size, BoxColors.Hurtbox, TRANSPARENCY)
		table.insert(boxSpecifications, boxSpecification)
	end

	self._pool:DrawBoxes(boxSpecifications)
end

function HurtboxVisualizer.Hide(self: HurtboxVisualizer): ()
	self._pool:Clear()
end

function HurtboxVisualizer.Destroy(self: HurtboxVisualizer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return HurtboxVisualizer
