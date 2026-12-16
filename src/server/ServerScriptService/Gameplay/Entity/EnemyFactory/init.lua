--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local CollisionBody = require(RKMNControllerFolder.CollisionBody)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local CollisionTolerances = require(RKMNControllerFolder.CollisionTolerances)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local EnemyFolder = script.Parent.Parent.Enemy
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local Entity = require(script.Parent.Entity)
local EnemyController = require(EnemyFolder.EnemyController)
local EnemyPhysicsResolver = require(EnemyFolder.EnemyPhysicsResolver)
local EnemySimulation = require(EnemyFolder.EnemySimulation)
local EnemyStateContext = require(EnemyFolder.EnemyStateContext)
local EnemyStateMachine = require(EnemyFolder.EnemyStateMachine)
local EnemyStateSet = require(EnemyFolder.EnemyStateSet)
local EntityIdMint = require(script.Parent.EntityIdMint)
local EntityRegistry = require(script.Parent.EntityRegistry)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyController = EnemyController.EnemyController
type EnemyDefinition = EnemyDefinition.EnemyDefinition
type EnemySimulation = EnemySimulation.EnemySimulation
type EnemyStateSet = EnemyStateSet.EnemyStateSet
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Entity = Entity.Entity
type EntityIdMint = EntityIdMint.EntityIdMint
type EntityRegistry = EntityRegistry.EntityRegistry
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

local EnemyFactory = {}
EnemyFactory.__index = EnemyFactory

export type EnemyFactoryDependencies = {
	HurtboxRegistry: HurtboxRegistry,
	IdMint: EntityIdMint,
	Registry: EntityRegistry,
	Simulation: EnemySimulation,
	World: WorldRoot,
}

type EnemyFactoryData = EnemyFactoryDependencies & {
	_controllersByEntity: { [Entity]: EnemyController },
}

type EnemyFactoryPrototype = typeof(EnemyFactory)

export type EnemyFactory = typeof(setmetatable(
	{} :: EnemyFactoryData,
	{} :: EnemyFactoryPrototype
))

function EnemyFactory.new(dependencies: EnemyFactoryDependencies): EnemyFactory
	local data: EnemyFactoryData = {
		HurtboxRegistry = dependencies.HurtboxRegistry,
		IdMint = dependencies.IdMint,
		Registry = dependencies.Registry,
		Simulation = dependencies.Simulation,
		World = dependencies.World,
		_controllersByEntity = {},
	}

	return setmetatable(data, EnemyFactory)
end

-- Movement collides with anything it can cast against, so the player must be able to pass through.
local function makePassable(model: Model): ()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
		end
	end
end

local function markForClients(model: Model, entity: Entity): ()
	model:SetAttribute(EnemyMarkers.IdAttribute, entity.Id)
	model:SetAttribute(EnemyMarkers.TypeAttribute, entity.Type)
	model:AddTag(EnemyMarkers.Tag)
end

-- A state set is the module named for the enemy type, so a new enemy's logic needs no registering.
local function findStateSet(enemyType: EnemyTypeID): EnemyStateSet
	local stateSetModule = EnemyFolder.EnemyStateSets:FindFirstChild(enemyType)
	assert(stateSetModule, `No state set for enemy type {enemyType}`)
	return require(stateSetModule :: ModuleScript) :: EnemyStateSet
end

local function buildController(self: EnemyFactory, model: Model, entity: Entity, definition: EnemyDefinition): EnemyController
	local rootPart = model.PrimaryPart
	assert(rootPart, `Enemy model {model.Name} has no PrimaryPart`)

	local body = CollisionBody.new(model, rootPart)
	local collisionQuery = CollisionQueryFacade.new(self.World, model, body, CollisionTolerances.Default)
	local physicsResolver = EnemyPhysicsResolver.new(rootPart, MovementStats.new(), collisionQuery)
	local context = EnemyStateContext.new({ PhysicsResolver = physicsResolver, CollisionQuery = collisionQuery })
	local stateSet = findStateSet(definition.Type)

	return EnemyController.new({
		Entity = entity,
		CollisionQuery = collisionQuery,
		PhysicsResolver = physicsResolver,
		StateMachine = EnemyStateMachine.new(context, stateSet.States, stateSet.InitialStateId),
	})
end

function EnemyFactory._stopRunning(self: EnemyFactory, entity: Entity): ()
	self.Registry:Unregister(entity)

	local controller = self._controllersByEntity[entity]
	if controller then
		self._controllersByEntity[entity] = nil
		self.Simulation:Unregister(controller)
		controller:Destroy()
	end
end

function EnemyFactory.BuildEnemy(self: EnemyFactory, model: Model, definition: EnemyDefinition): Entity
	makePassable(model)

	local entity = Entity.new({
		Id = self.IdMint:MintId(),
		Team = Team.Enemy :: Team.Team,
		Type = definition.Type,
		Model = model,
		MaxHealth = definition.MaxHealth,
		HurtboxRegistry = self.HurtboxRegistry,
	})

	markForClients(model, entity)
	self.Registry:Register(entity)

	local controller = buildController(self, model, entity, definition)
	self._controllersByEntity[entity] = controller
	self.Simulation:Register(controller)
	entity.Died:Connect(function()
		self:_stopRunning(entity)
	end)

	return entity
end

function EnemyFactory.DestroyEntity(self: EnemyFactory, entity: Entity): ()
	self:_stopRunning(entity)
	entity:Destroy()
end

return EnemyFactory
