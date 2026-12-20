local RKMNControllerFolder = script.Parent.Parent
local BaseState = require(game:GetService("ReplicatedStorage").Core.BaseState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local TimerID = require(RKMNControllerFolder.TimerIDs)
local StateMachine = require(game:GetService("ReplicatedStorage").Core.StateMachine)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)

local DashState = setmetatable({}, BaseState)
DashState.__index = DashState

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine

export type DashState = BaseState

function DashState.new()
    local base = BaseState.new(MovementStateID.Dash) :: BaseState
    local self = setmetatable(base, DashState)
	return self :: DashState
end

function DashState.OnEnter(self: DashState, stateMachine: StateMachine): ()
	local context = stateMachine.Context
	context.TimerRegistry:StartTimer(TimerID.Dash, MovementConfig.MaxDashDuration)
	context.CollisionQuery:SetLedgeGuard(true)
end

local function attemptExitToJumpState(stateMachine: StateMachine): boolean
	local playerInput = stateMachine.Context.PlayerInput
	if not playerInput:HasBufferedJump() then
		return false
	end

	playerInput:ConsumeJumpBuffer()
	stateMachine:ChangeState(MovementStateID.Jump)
	return true
end

local function attemptExitToIdleState(stateMachine: StateMachine)
	local context = stateMachine.Context
	local lastSweep = context.CollisionQuery:GetLastSweepResolution()
	local isBlocked: boolean = lastSweep ~= nil and (lastSweep.SurfaceHits.HitWall or lastSweep.SurfaceHits.HitLedge)
	local isDashFinished: boolean = context.TimerRegistry:IsComplete(TimerID.Dash)
	local hasReleasedDash: boolean = not context.PlayerInput:IsHoldingDashTrigger()

	if isBlocked or isDashFinished or hasReleasedDash then
		stateMachine:ChangeState(MovementStateID.Idle)
		return true
	end

	return false
end

local function attemptExitToFreefallState(stateMachine: StateMachine): boolean
	local context = stateMachine.Context
	if not context.CollisionQuery:IsGrounded() then
		stateMachine:ChangeState(MovementStateID.Freefall)
		return true
	end

	return false
end

local function attemptExitDashState(stateMachine: StateMachine): boolean
	local successfullyExited = (attemptExitToFreefallState(stateMachine) 
		or attemptExitToJumpState(stateMachine) 
		or attemptExitToIdleState(stateMachine))
	
	return successfullyExited
end

local function driveDashMovement(stateMachine: StateMachine): ()
	local physicsResolver = stateMachine.Context.PhysicsResolver
	physicsResolver:MoveInDirection(physicsResolver:GetFacingDirection(), MovementConfig.DashSpeed)
end

function DashState.OnStep(self: DashState, stateMachine: StateMachine, dt: number): ()
	if attemptExitDashState(stateMachine) then
		return
	end

	driveDashMovement(stateMachine)
end

function DashState.OnExit(self: DashState, stateMachine: StateMachine)
	local context = stateMachine.Context
	context.TimerRegistry:Cancel(TimerID.Dash)
	context.CollisionQuery:SetLedgeGuard(false)
end

table.freeze(DashState)

return DashState
