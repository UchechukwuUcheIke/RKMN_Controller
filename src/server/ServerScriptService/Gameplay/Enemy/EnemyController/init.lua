--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local Enemy = require(script.Parent.Enemy)
local EnemyFlightPhysicsResolver = require(script.Parent.EnemyFlightPhysicsResolver)
local GroundedPhysicsResolver = require(ReplicatedStorage.Gameplay.RKMNController.PhysicsResolver.GroundedPhysicsResolver)
local EnemyStateMachine = require(script.Parent.EnemyStateMachine)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type EnemyFlightPhysicsResolver = EnemyFlightPhysicsResolver.EnemyFlightPhysicsResolver
type GroundedPhysicsResolver = GroundedPhysicsResolver.GroundedPhysicsResolver
type EnemyStateMachine = EnemyStateMachine.EnemyStateMachine
type Enemy = Enemy.Enemy

local EnemyController = {}
EnemyController.__index = EnemyController

export type EnemyControllerDependencies = {
	Enemy: Enemy,
	CollisionQuery: CollisionQueryFacade?,
	PhysicsResolver: GroundedPhysicsResolver | EnemyFlightPhysicsResolver,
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
		Enemy = dependencies.Enemy,
		CollisionQuery = dependencies.CollisionQuery,
		PhysicsResolver = dependencies.PhysicsResolver,
		StateMachine = dependencies.StateMachine,
	}

	return setmetatable(data, EnemyController)
end

function EnemyController.Update(self: EnemyController, dt: number): ()
	if self.CollisionQuery then
		self.CollisionQuery:UpdateState()
	end

	self.StateMachine:Update(dt)
	self.PhysicsResolver:Resolve(dt)
	self.Enemy:MoveHurtboxToModel()
end

function EnemyController.Destroy(self: EnemyController): ()
	self.StateMachine:Destroy()
end

return EnemyController
