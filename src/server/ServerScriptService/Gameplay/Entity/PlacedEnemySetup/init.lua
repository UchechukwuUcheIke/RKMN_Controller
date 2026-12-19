--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)
local Entity = require(script.Parent.Entity)
local EnemyFactory = require(script.Parent.EnemyFactory)
local EnemyDespawner = require(script.Parent.Parent.Enemy.EnemyDespawner)

type EnemyDespawner = EnemyDespawner.EnemyDespawner
type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Entity = Entity.Entity
type EnemyFactory = EnemyFactory.EnemyFactory

local ENEMY_TYPES_BY_PLACEMENT_TAG: { [string]: EnemyTypeID } = {
	DummyEnemy = EnemyTypeIDs.Dummy,
}

local PlacedEnemySetup = {}


function PlacedEnemySetup.Setup(factory: EnemyFactory, despawner: EnemyDespawner, definitions: EnemyDefinitionRegistry): ()
	local entitiesByModel: { [Instance]: Entity } = {}

	local function addTaggedModel(placementTag: string, instance: Instance)
		local isNewEnemy = not entitiesByModel[instance] and instance:IsA("Model") and instance:IsDescendantOf(workspace)
		if not isNewEnemy then
			return
		end

		local definition = definitions:GetDefinitionForType(ENEMY_TYPES_BY_PLACEMENT_TAG[placementTag])
		entitiesByModel[instance] = factory:BuildEnemy(instance :: Model, definition)
	end

	local function removeTaggedModel(instance: Instance)
		local entity = entitiesByModel[instance]
		if not entity then
			return
		end

		entitiesByModel[instance] = nil
		despawner:Despawn(entity)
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
