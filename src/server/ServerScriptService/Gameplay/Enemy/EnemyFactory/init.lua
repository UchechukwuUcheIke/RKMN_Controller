--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local EnemyMovementType = require(CombatFolder.Enemy.EnemyMovementType)
local CollisionBody = require(RKMNControllerFolder.CollisionBody)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local CollisionTolerances = require(RKMNControllerFolder.CollisionTolerances)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local EnemyFolder = script.Parent
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local Enemy = require(script.Parent.Enemy)
local EnemyController = require(EnemyFolder.EnemyController)
local EnemyFlightPhysicsResolver = require(EnemyFolder.EnemyFlightPhysicsResolver)
local GroundedPhysicsResolver = require(ReplicatedStorage.Gameplay.RKMNController.PhysicsResolver.GroundedPhysicsResolver)
local EnemySimulation = require(EnemyFolder.EnemySimulation)
local EnemyStateContext = require(EnemyFolder.EnemyStateContext)
local EnemyStateMachine = require(EnemyFolder.EnemyStateMachine)
local EnemyStateSet = require(EnemyFolder.EnemyStateSet)
local EnemyIdMint = require(script.Parent.EnemyIdMint)
local EnemyRegistry = require(script.Parent.EnemyRegistry)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyController = EnemyController.EnemyController
type EnemyDefinition = EnemyDefinition.EnemyDefinition
type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type EnemyFlightPhysicsResolver = EnemyFlightPhysicsResolver.EnemyFlightPhysicsResolver
type EnemyMovementType = EnemyMovementType.EnemyMovementType
type GroundedPhysicsResolver = GroundedPhysicsResolver.GroundedPhysicsResolver
type EnemySimulation = EnemySimulation.EnemySimulation
type EnemyStateSet = EnemyStateSet.EnemyStateSet
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Enemy = Enemy.Enemy
type EnemyIdMint = EnemyIdMint.EnemyIdMint
type EnemyRegistry = EnemyRegistry.EnemyRegistry
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local EnemyFactory = {}
EnemyFactory.__index = EnemyFactory

local STAND_IN_SIZE = Vector3.new(4, 4, 4)

export type EnemyFactoryDependencies = {
	Definitions: EnemyDefinitionRegistry,
	HurtboxRegistry: HurtboxRegistry,
	IdMint: EnemyIdMint,
	PlayerPositionStore: PlayerPositionStore,
	Registry: EnemyRegistry,
	Simulation: EnemySimulation,
	World: WorldRoot,
}

type EnemyFactoryData = EnemyFactoryDependencies

type EnemyFactoryPrototype = typeof(EnemyFactory)

export type EnemyFactory = typeof(setmetatable(
	{} :: EnemyFactoryData,
	{} :: EnemyFactoryPrototype
))

function EnemyFactory.new(dependencies: EnemyFactoryDependencies): EnemyFactory
	local data: EnemyFactoryData = {
		Definitions = dependencies.Definitions,
		HurtboxRegistry = dependencies.HurtboxRegistry,
		IdMint = dependencies.IdMint,
		PlayerPositionStore = dependencies.PlayerPositionStore,
		Registry = dependencies.Registry,
		Simulation = dependencies.Simulation,
		World = dependencies.World,
	}

	return setmetatable(data, EnemyFactory)
end

local function makeIntangible(model: Model): ()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
		end
	end
end

local function markForClients(model: Model, enemy: Enemy): ()
	model:SetAttribute(EnemyMarkers.IdAttribute, enemy.Id)
	model:SetAttribute(EnemyMarkers.TypeAttribute, enemy.Type)
	model:AddTag(EnemyMarkers.Tag)
end

local function findStateSet(enemyType: EnemyTypeID): EnemyStateSet
	local stateSetModule = EnemyFolder.EnemyStateSets:FindFirstChild(enemyType)
	assert(stateSetModule, `No state set for enemy type {enemyType}`)
	return require(stateSetModule :: ModuleScript) :: EnemyStateSet
end

local function buildGroundedMovementComponents(
	self: EnemyFactory,
	model: Model,
	rootPart: BasePart
): (GroundedPhysicsResolver, CollisionQueryFacade?)
	local body = CollisionBody.new(model, rootPart)
	local collisionQuery = CollisionQueryFacade.new(self.World, model, body, CollisionTolerances.Default)

	return GroundedPhysicsResolver.new(rootPart, MovementStats.new(), collisionQuery), collisionQuery
end

local function buildFlyingMovementComponents(rootPart: BasePart): (EnemyFlightPhysicsResolver, CollisionQueryFacade?)
	return EnemyFlightPhysicsResolver.new(rootPart), nil
end

local function buildMovementComponents(
	self: EnemyFactory,
	model: Model,
	rootPart: BasePart,
	movement: EnemyMovementType
): (GroundedPhysicsResolver | EnemyFlightPhysicsResolver, CollisionQueryFacade?)
	if movement == EnemyMovementType.Flying then
		return buildFlyingMovementComponents(rootPart)
	end

	return buildGroundedMovementComponents(self, model, rootPart)
end

local function buildController(self: EnemyFactory, model: Model, enemy: Enemy, definition: EnemyDefinition): EnemyController
	local rootPart = model.PrimaryPart
	assert(rootPart, `Enemy model {model.Name} has no PrimaryPart`)

	local physicsResolver, collisionQuery = buildMovementComponents(self, model, rootPart, definition.Movement)
	local context = EnemyStateContext.new({
		PhysicsResolver = physicsResolver,
		CollisionQuery = collisionQuery,
		PlayerPositions = self.PlayerPositionStore,
		SpawnPosition = rootPart.Position,
	})
	local stateSet = findStateSet(definition.Type)

	return EnemyController.new({
		Enemy = enemy,
		CollisionQuery = collisionQuery,
		PhysicsResolver = physicsResolver,
		StateMachine = EnemyStateMachine.new(context, stateSet.States, stateSet.InitialStateId),
	})
end

local function makeStandInModel(enemyType: EnemyTypeID): Model
	local rootPart = Instance.new("Part")
	rootPart.Name = "Root"
	rootPart.Size = STAND_IN_SIZE

	local model = Instance.new("Model")
	model.Name = enemyType
	rootPart.Parent = model
	model.PrimaryPart = rootPart

	return model
end

local function getEnemyModel(enemyType: EnemyTypeID): Model
	--TODO: Replace with code for actually getting enemy model from ServerStorage
	return makeStandInModel(enemyType)
end

function EnemyFactory.BuildEnemy(self: EnemyFactory, model: Model, definition: EnemyDefinition): Enemy
	makeIntangible(model)

	local enemy = Enemy.new({
		Id = self.IdMint:MintId(),
		Team = Team.Enemy :: Team.Team,
		Type = definition.Type,
		Model = model,
		MaxHealth = definition.MaxHealth,
		HurtboxRegistry = self.HurtboxRegistry,
	})

	markForClients(model, enemy)
	self.Registry:Register(enemy)

	self.Simulation:Register(buildController(self, model, enemy, definition))

	return enemy
end

function EnemyFactory.BuildEnemyAt(self: EnemyFactory, enemyType: EnemyTypeID, position: Vector3): Enemy
	local definition = self.Definitions:GetDefinitionForType(enemyType)
	local model = getEnemyModel(enemyType)
	local newCFrame = CFrame.new(position)
	model:PivotTo(newCFrame)
	model.Parent = self.World

	return self:BuildEnemy(model, definition)
end

return EnemyFactory
