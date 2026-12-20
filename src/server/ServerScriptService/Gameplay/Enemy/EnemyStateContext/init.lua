--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local EnemyPhysicsResolver = require(script.Parent.EnemyPhysicsResolver)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyPhysicsResolver = EnemyPhysicsResolver.EnemyPhysicsResolver
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local EnemyStateContext = {}
EnemyStateContext.__index = EnemyStateContext

export type EnemyStateContextDependencies = {
	PhysicsResolver: EnemyPhysicsResolver,
	CollisionQuery: CollisionQueryFacade,
	PlayerPositions: PlayerPositionStore,
}

type EnemyStateContextData = {
	PhysicsResolver: EnemyPhysicsResolver,
	CollisionQuery: CollisionQueryFacade,
	PlayerPositions: PlayerPositionStore,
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
		PreviousStateId = nil,
	}

	return setmetatable(data, EnemyStateContext)
end

function EnemyStateContext.Destroy(self: EnemyStateContext): ()
	self.CollisionQuery:Destroy()
end

return EnemyStateContext
