--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)

type BoxSpecification = BoxSpecification.BoxSpecification
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

const TRANSPARENCY = 0.75

return function(registry: HurtboxRegistry): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, hurtbox in registry:GetEnabledHurtboxes() do
		local bounds = hurtbox:GetBounds()
		local boxSpecification = BoxSpecification.new(bounds.Center, bounds.Size, BoxColors.Hurtbox, TRANSPARENCY)
		table.insert(boxSpecifications, boxSpecification)
	end

	return boxSpecifications
end
