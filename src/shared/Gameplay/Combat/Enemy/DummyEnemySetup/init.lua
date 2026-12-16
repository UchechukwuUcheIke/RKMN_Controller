--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DummyEnemy = require(CombatFolder.Enemy.DummyEnemy)
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)

type DummyEnemy = DummyEnemy.DummyEnemy
type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

local TAG = "DummyEnemy"
local FIRST_OWNER_ID = -1000

local DummyEnemySetup = {}

local function makePassable(model: Model): ()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
		end
	end
end

-- Brings every tagged model in the workspace to life, including ones that appear later.
function DummyEnemySetup.Setup(
	hurtboxRegistry: HurtboxRegistry,
	definitions: EnemyDefinitionRegistry
): (enemyId: number) -> DummyEnemy?
	local definition = definitions:GetDefinitionForType(EnemyTypeIDs.Dummy)
	local enemies: { [Instance]: DummyEnemy } = {}
	local enemiesById: { [number]: DummyEnemy } = {}
	local nextOwnerId = FIRST_OWNER_ID

	local function add(instance: Instance)
		local isNewDummy = not enemies[instance] and instance:IsA("Model") and instance:IsDescendantOf(workspace)
		if not isNewDummy then
			return
		end

		local model = instance :: Model
		makePassable(model)
		local enemy = DummyEnemy.new(model, nextOwnerId, definition.MaxHealth, hurtboxRegistry)
		enemies[model] = enemy
		enemiesById[nextOwnerId] = enemy
		model:SetAttribute(EnemyMarkers.IdAttribute, nextOwnerId)
		model:SetAttribute(EnemyMarkers.TypeAttribute, definition.Type)
		model:AddTag(EnemyMarkers.Tag)
		nextOwnerId -= 1
	end

	local function remove(instance: Instance)
		local enemy = enemies[instance]
		if not enemy then
			return
		end

		enemies[instance] = nil
		enemy:Destroy()
	end

	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(remove)

	for _, instance in CollectionService:GetTagged(TAG) do
		-- Spawned so that one badly built model does not stop the rest.
		task.spawn(add, instance)
	end

	return function(enemyId: number): DummyEnemy?
		return enemiesById[enemyId]
	end
end

return DummyEnemySetup
