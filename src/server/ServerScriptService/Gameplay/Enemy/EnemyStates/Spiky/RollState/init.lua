--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Core.BaseState)
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local StateTypes = require(ReplicatedStorage.Core.StateTypes)
local EnemyGroundedPhysicsResolver = require(script.Parent.Parent.Parent.EnemyGroundedPhysicsResolver)
local EnemyStateContext = require(script.Parent.Parent.Parent.EnemyStateContext)

type BaseState = BaseState.BaseState
type Direction = Direction.Direction
type EnemyGroundedPhysicsResolver = EnemyGroundedPhysicsResolver.EnemyGroundedPhysicsResolver
type EnemyStateContext = EnemyStateContext.EnemyStateContext
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type StateMachine = StateTypes.StateMachine

local RollState = {}
RollState.__index = RollState

RollState.StateId = "Roll"

export type RollStateConfig = {
	Speed: number,
}

type RollStateData = {
	Id: string,
	_speed: number,
}

export type RollState = typeof(setmetatable({} :: RollStateData, RollState))

local function getOppositeOfDirection(direction: Direction): Direction
	return if direction == Direction.Right then Direction.Left else Direction.Right
end

local function directionTowardNearestPlayer(context: EnemyStateContext): Direction
	local ownPosition = context.PhysicsResolver:GetPosition()
	local playerPosition: Vector3? = context.PlayerPositions:FindNearestPlayerPosition(ownPosition)
	if playerPosition and playerPosition.X > ownPosition.X then
		return Direction.Right
	end

	return Direction.Left
end

local function hitWallLastFrame(collisionQuery: CollisionQueryFacade?): boolean
	assert(collisionQuery, "A grounded enemy always has a collision query")
	local lastSweep = collisionQuery:GetLastSweepResolution()
	return lastSweep ~= nil and lastSweep.SurfaceHits.HitWall
end

function RollState.new(config: RollStateConfig): BaseState
	local state = setmetatable({
		Id = RollState.StateId,
		_speed = config.Speed,
	}, RollState)

	return state :: any
end

function RollState.OnEnter(self: RollState, stateMachine: StateMachine): ()
	local context = stateMachine.Context :: EnemyStateContext
	local physicsResolver = context.PhysicsResolver :: EnemyGroundedPhysicsResolver
	physicsResolver:MoveInDirection(directionTowardNearestPlayer(context), self._speed)
end

function RollState.OnStep(self: RollState, stateMachine: StateMachine, _deltaTime: number): ()
	local context = stateMachine.Context :: EnemyStateContext
	local physicsResolver = context.PhysicsResolver :: EnemyGroundedPhysicsResolver
	local collisionQuery = context.CollisionQuery
	local facingDirection = physicsResolver:GetFacingDirection()
	local direction = if hitWallLastFrame(collisionQuery) then getOppositeOfDirection(facingDirection) else facingDirection

	physicsResolver:MoveInDirection(direction, self._speed)
end

return RollState
