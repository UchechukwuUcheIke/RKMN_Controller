--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Gameplay.RKMNController.BaseState)
local CollisionQueryFacade = require(ReplicatedStorage.Gameplay.RKMNController.CollisionQuery.CollisionQueryFacade)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local EnemyStateContext = require(script.Parent.Parent.Parent.EnemyStateContext)

type BaseState = BaseState.BaseState
type Direction = Direction.Direction
type EnemyStateContext = EnemyStateContext.EnemyStateContext
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade

local RollState = {}
RollState.__index = RollState

RollState.StateId = "Roll"

export type RollStateConfig = {
	Speed: number,
}

type RunningMachine = {
	Context: EnemyStateContext,
}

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

local function hitWallLastFrame(collisionQuery: CollisionQueryFacade): boolean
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

function RollState.OnEnter(self: any, machine: RunningMachine): ()
	local context = machine.Context
	context.PhysicsResolver:MoveInDirection(directionTowardNearestPlayer(context), self._speed)
end

function RollState.OnStep(self: any, machine: RunningMachine, _deltaTime: number): ()
	local context = machine.Context
	local physicsResolver = context.PhysicsResolver
	local collisionQuery = context.CollisionQuery
	local facingDirection = physicsResolver:GetFacingDirection()
	local direction = if hitWallLastFrame(collisionQuery) then getOppositeOfDirection(facingDirection) else facingDirection

	physicsResolver:MoveInDirection(direction, self._speed)
end

return RollState
