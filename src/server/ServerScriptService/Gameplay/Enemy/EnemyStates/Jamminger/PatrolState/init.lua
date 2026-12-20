--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Core.BaseState)
local StateTypes = require(ReplicatedStorage.Core.StateTypes)
local EnemyFlightPhysicsResolver = require(script.Parent.Parent.Parent.EnemyFlightPhysicsResolver)
local EnemyStateContext = require(script.Parent.Parent.Parent.EnemyStateContext)

type BaseState = BaseState.BaseState
type EnemyFlightPhysicsResolver = EnemyFlightPhysicsResolver.EnemyFlightPhysicsResolver
type EnemyStateContext = EnemyStateContext.EnemyStateContext
type StateMachine = StateTypes.StateMachine

local PatrolState = {}
PatrolState.__index = PatrolState

PatrolState.StateId = "Patrol"

export type PatrolStateConfig = {
	Axis: Vector3,
	Distance: number,
	Speed: number,
}

type PatrolStateData = {
	Id: string,
	_axis: Vector3,
	_distance: number,
	_speed: number,
}

export type PatrolState = typeof(setmetatable({} :: PatrolStateData, PatrolState))

const TOWARD_AXIS_END = 1
const TOWARD_AXIS_START = -1

local function chooseTravelSign(self: PatrolState, offsetAlongAxis: number, velocityAlongAxis: number): number
	if offsetAlongAxis >= self._distance then
		return TOWARD_AXIS_START
	end

	if offsetAlongAxis <= -self._distance then
		return TOWARD_AXIS_END
	end

	return if velocityAlongAxis < 0 then TOWARD_AXIS_START else TOWARD_AXIS_END
end

local function steer(self: PatrolState, stateMachine: StateMachine): ()
	local context = stateMachine.Context :: EnemyStateContext
	local flightResolver = context.PhysicsResolver :: EnemyFlightPhysicsResolver
	local offsetAlongAxis = (flightResolver:GetPosition() - context.SpawnPosition):Dot(self._axis)
	local velocityAlongAxis = flightResolver:GetVelocity():Dot(self._axis)
	local sign = chooseTravelSign(self, offsetAlongAxis, velocityAlongAxis)

	flightResolver:SetVelocity(self._axis * sign * self._speed)
end

function PatrolState.new(config: PatrolStateConfig): BaseState
	assert(config.Distance > 0, "PatrolState Distance must be positive")

	local state = setmetatable({
		Id = PatrolState.StateId,
		_axis = config.Axis.Unit,
		_distance = config.Distance,
		_speed = config.Speed,
	}, PatrolState)

	return state :: any
end

function PatrolState.OnEnter(self: PatrolState, stateMachine: StateMachine): ()
	steer(self, stateMachine)
end

function PatrolState.OnStep(self: PatrolState, stateMachine: StateMachine, _deltaTime: number): ()
	steer(self, stateMachine)
end

return PatrolState
