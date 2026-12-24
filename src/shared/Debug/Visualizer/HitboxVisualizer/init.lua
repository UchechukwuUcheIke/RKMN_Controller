--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local Hitbox = require(ReplicatedStorage.Gameplay.Combat.Hitbox.Hitbox)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)

type BoxSpecification = BoxSpecification.BoxSpecification
type Hitbox = Hitbox.Hitbox
type HitboxRegistry = HitboxRegistry.HitboxRegistry

const BOX_TRANSPARENCY = 0.35
const SWEEP_TRANSPARENCY = 0.8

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

return function(registry: HitboxRegistry): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}

	for _, hitbox in registry:GetEnabledHitboxes() do
		addBoxSpecificationsFor(boxSpecifications, hitbox)
	end

	return boxSpecifications
end
