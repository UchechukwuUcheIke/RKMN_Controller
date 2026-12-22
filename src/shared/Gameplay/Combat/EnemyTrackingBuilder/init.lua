--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local EnemyContactHitboxTracker = require(CombatFolder.EnemyContactHitboxTracker)
local EnemyHurtboxTracker = require(CombatFolder.EnemyHurtboxTracker)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local HitboxRegistry = require(CombatFolder.Hitbox.HitboxRegistry)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type HitboxRegistry = HitboxRegistry.HitboxRegistry
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type Step = SimulationLoop.Step

local EnemyTrackingBuilder = {}

function EnemyTrackingBuilder.Build(
	hurtboxRegistry: HurtboxRegistry,
	hitboxRegistry: HitboxRegistry,
	definitions: EnemyDefinitionRegistry
): Step
	local hurtboxes = EnemyHurtboxTracker.new(hurtboxRegistry)
	local contactHitboxes = EnemyContactHitboxTracker.new(hitboxRegistry, definitions)

	local function track(instance: Instance)
		if instance:IsA("Model") then
			hurtboxes:Track(instance)
			contactHitboxes:Track(instance)
		end
	end

	CollectionService:GetInstanceAddedSignal(EnemyMarkers.Tag):Connect(track)
	CollectionService:GetInstanceRemovedSignal(EnemyMarkers.Tag):Connect(function(instance: Instance)
		hurtboxes:Untrack(instance :: Model)
		contactHitboxes:Untrack(instance :: Model)
	end)

	for _, instance in CollectionService:GetTagged(EnemyMarkers.Tag) do
		task.spawn(track, instance)
	end

	return function()
		hurtboxes:UpdateHurtboxes()
		contactHitboxes:UpdateHitboxes()
	end
end

return EnemyTrackingBuilder
