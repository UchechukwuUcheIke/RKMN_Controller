--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)
local Entity = require(script.Parent.Entity)
local EnemyFactory = require(script.Parent.EnemyFactory)

type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Entity = Entity.Entity
type EnemyFactory = EnemyFactory.EnemyFactory

-- Enemies placed by hand in Studio, until spawn points place them instead.
local ENEMY_TYPES_BY_PLACEMENT_TAG: { [string]: EnemyTypeID } = {
	DummyEnemy = EnemyTypeIDs.Dummy,
}

local PlacedEnemySetup = {}

-- Brings every tagged model in the workspace to life, including ones that appear later.
function PlacedEnemySetup.Setup(factory: EnemyFactory, definitions: EnemyDefinitionRegistry): ()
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
		factory:DestroyEntity(entity)
	end

	for placementTag in ENEMY_TYPES_BY_PLACEMENT_TAG do
		CollectionService:GetInstanceAddedSignal(placementTag):Connect(function(instance: Instance)
			addTaggedModel(placementTag, instance)
		end)
		CollectionService:GetInstanceRemovedSignal(placementTag):Connect(removeTaggedModel)

		for _, instance in CollectionService:GetTagged(placementTag) do
			-- Spawned so that one badly built model does not stop the rest.
			task.spawn(addTaggedModel, placementTag, instance)
		end
	end
end

return PlacedEnemySetup
