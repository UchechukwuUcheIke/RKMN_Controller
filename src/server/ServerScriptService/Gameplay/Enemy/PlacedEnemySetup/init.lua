--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)
local Enemy = require(script.Parent.Enemy)
local EnemyFactory = require(script.Parent.EnemyFactory)
local EnemyDespawner = require(script.Parent.EnemyDespawner)

type EnemyDespawner = EnemyDespawner.EnemyDespawner
type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Enemy = Enemy.Enemy
type EnemyFactory = EnemyFactory.EnemyFactory

local ENEMY_TYPES_BY_PLACEMENT_TAG: { [string]: EnemyTypeID } = {
	DummyEnemy = EnemyTypeIDs.Dummy,
}

local PlacedEnemySetup = {}


function PlacedEnemySetup.Setup(factory: EnemyFactory, despawner: EnemyDespawner, definitions: EnemyDefinitionRegistry): ()
	local enemiesByModel: { [Instance]: Enemy } = {}

	local function addTaggedModel(placementTag: string, instance: Instance)
		local isNewEnemy = not enemiesByModel[instance] and instance:IsA("Model") and instance:IsDescendantOf(workspace)
		if not isNewEnemy then
			return
		end

		local definition = definitions:GetDefinitionForType(ENEMY_TYPES_BY_PLACEMENT_TAG[placementTag])
		enemiesByModel[instance] = factory:BuildEnemy(instance :: Model, definition)
	end

	local function removeTaggedModel(instance: Instance)
		local enemy = enemiesByModel[instance]
		if not enemy then
			return
		end

		enemiesByModel[instance] = nil
		despawner:Despawn(enemy)
	end

	for placementTag in ENEMY_TYPES_BY_PLACEMENT_TAG do
		CollectionService:GetInstanceAddedSignal(placementTag):Connect(function(instance: Instance)
			addTaggedModel(placementTag, instance)
		end)
		CollectionService:GetInstanceRemovedSignal(placementTag):Connect(removeTaggedModel)

		for _, instance in CollectionService:GetTagged(placementTag) do
			task.spawn(addTaggedModel, placementTag, instance)
		end
	end
end

return PlacedEnemySetup
