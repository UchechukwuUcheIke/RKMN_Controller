local RKMNControllerFolder = script.Parent.Parent
local BaseState = require(game:GetService("ReplicatedStorage").Core.BaseState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local TimerID = require(RKMNControllerFolder.TimerIDs)
local StateMachine = require(game:GetService("ReplicatedStorage").Core.StateMachine)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)

local StunState = setmetatable({}, BaseState)
StunState.__index = StunState

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine
export type StunState = BaseState

function StunState.new(): StunState
    local base = BaseState.new(MovementStateID.Stun) :: BaseState
    local self = setmetatable(base, StunState)
    return self :: StunState
end

function StunState.OnEnter(self: StunState, stateMachine: StateMachine): ()
    local context = stateMachine.Context
    context.TimerRegistry:StartTimer(TimerID.Stun, MovementConfig.StunDuration)
    context.PhysicsResolver:CutRise()
end

local function attemptExitStunState(stateMachine: StateMachine): boolean
    local context = stateMachine.Context
    if not context.TimerRegistry:IsComplete(TimerID.Stun) then
        return false
    end

    local nextStateId = if context.CollisionQuery:IsGrounded() then MovementStateID.Idle else MovementStateID.Freefall
    stateMachine:ChangeState(nextStateId)
    return true
end

local function driveKnockback(stateMachine: StateMachine): ()
    local physicsResolver = stateMachine.Context.PhysicsResolver
    local facing = physicsResolver:GetFacingDirection()
    physicsResolver:SetTargetXVelocity(-facing.X * MovementConfig.KnockbackSpeed, facing)
end

function StunState.OnStep(self: StunState, stateMachine: StateMachine, dt: number): ()
    if attemptExitStunState(stateMachine) then
        return
    end

    driveKnockback(stateMachine)
end

function StunState.OnExit(self: StunState, stateMachine: StateMachine): ()
    stateMachine.Context.TimerRegistry:Cancel(TimerID.Stun)
end

table.freeze(StunState)

return StunState
