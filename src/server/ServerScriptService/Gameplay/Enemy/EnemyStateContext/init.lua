--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local EnemyFlightPhysicsResolver = require(script.Parent.EnemyFlightPhysicsResolver)
local GroundedPhysicsResolver = require(ReplicatedStorage.Gameplay.RKMNController.PhysicsResolver.GroundedPhysicsResolver)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyFlightPhysicsResolver = EnemyFlightPhysicsResolver.EnemyFlightPhysicsResolver
type GroundedPhysicsResolver = GroundedPhysicsResolver.GroundedPhysicsResolver
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local EnemyStateContext = {}
EnemyStateContext.__index = EnemyStateContext

export type EnemyStateContextDependencies = {
	PhysicsResolver: GroundedPhysicsResolver | EnemyFlightPhysicsResolver,
	CollisionQuery: CollisionQueryFacade?,
	PlayerPositions: PlayerPositionStore,
	SpawnPosition: Vector3,
}

type EnemyStateContextData = {
	PhysicsResolver: GroundedPhysicsResolver | EnemyFlightPhysicsResolver,
	CollisionQuery: CollisionQueryFacade?,
	PlayerPositions: PlayerPositionStore,
	SpawnPosition: Vector3,
	PreviousStateId: string?,
}

type EnemyStateContextPrototype = typeof(EnemyStateContext)

export type EnemyStateContext = typeof(setmetatable(
	{} :: EnemyStateContextData,
	{} :: EnemyStateContextPrototype
))

function EnemyStateContext.new(dependencies: EnemyStateContextDependencies): EnemyStateContext
	local data: EnemyStateContextData = {
		PhysicsResolver = dependencies.PhysicsResolver,
		CollisionQuery = dependencies.CollisionQuery,
		PlayerPositions = dependencies.PlayerPositions,
		SpawnPosition = dependencies.SpawnPosition,
		PreviousStateId = nil,
	}

	return setmetatable(data, EnemyStateContext)
end

function EnemyStateContext.Destroy(self: EnemyStateContext): ()
	if self.CollisionQuery then
		self.CollisionQuery:Destroy()
	end
end

return EnemyStateContext
