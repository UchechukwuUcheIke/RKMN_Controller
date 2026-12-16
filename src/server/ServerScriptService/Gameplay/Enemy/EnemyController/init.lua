--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local Entity = require(script.Parent.Parent.Entity.Entity)
local EnemyPhysicsResolver = require(script.Parent.EnemyPhysicsResolver)
local EnemyStateMachine = require(script.Parent.EnemyStateMachine)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyPhysicsResolver = EnemyPhysicsResolver.EnemyPhysicsResolver
type EnemyStateMachine = EnemyStateMachine.EnemyStateMachine
type Entity = Entity.Entity

local EnemyController = {}
EnemyController.__index = EnemyController

export type EnemyControllerDependencies = {
	Entity: Entity,
	CollisionQuery: CollisionQueryFacade,
	PhysicsResolver: EnemyPhysicsResolver,
	StateMachine: EnemyStateMachine,
}

type EnemyControllerData = EnemyControllerDependencies

type EnemyControllerPrototype = typeof(EnemyController)

export type EnemyController = typeof(setmetatable(
	{} :: EnemyControllerData,
	{} :: EnemyControllerPrototype
))

function EnemyController.new(dependencies: EnemyControllerDependencies): EnemyController
	local data: EnemyControllerData = {
		Entity = dependencies.Entity,
		CollisionQuery = dependencies.CollisionQuery,
		PhysicsResolver = dependencies.PhysicsResolver,
		StateMachine = dependencies.StateMachine,
	}

	return setmetatable(data, EnemyController)
end

function EnemyController.Update(self: EnemyController, dt: number): ()
	self.CollisionQuery:UpdateState()
	self.StateMachine:Update(dt)
	self.PhysicsResolver:Resolve(dt)
	self.Entity:MoveHurtboxToModel()
end

function EnemyController.Destroy(self: EnemyController): ()
	self.StateMachine:Destroy()
	self.CollisionQuery:Destroy()
end

return EnemyController
