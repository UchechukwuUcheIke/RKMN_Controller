local RKMNControllerFolder = script.Parent.Parent
local BaseState = require(game:GetService("ReplicatedStorage").Core.BaseState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local TimerID = require(RKMNControllerFolder.TimerIDs)
local StateMachine = require(game:GetService("ReplicatedStorage").Core.StateMachine)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)
local AirborneBehavior = require(script.Parent.AirborneBehavior)

local FreefallState = setmetatable({}, BaseState)
FreefallState.__index = FreefallState

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine
export type FreefallState = BaseState

function FreefallState.new(): FreefallState
    local base = BaseState.new(MovementStateID.Freefall) :: BaseState
    local self = setmetatable(base, FreefallState)
    return self :: FreefallState
end

local function startWallCoyoteWindow(context): ()
    if context.PreviousStateId ~= MovementStateID.WallSlide then
        return
    end

    context.TimerRegistry:StartTimer(TimerID.WallCoyoteTime,MovementConfig.WallCoyoteTime)
end

function FreefallState.OnEnter(self: FreefallState, stateMachine: StateMachine): ()
    local context = stateMachine.Context
    AirborneBehavior.RefreshDashJumpFlag(context)
    startWallCoyoteWindow(context)
end

local function attemptExitToCoyoteWallJump(stateMachine: StateMachine): boolean
    local context = stateMachine.Context
    local playerInput = context.PlayerInput
    local isCoyoteTimeWindowOpen = not context.TimerRegistry:IsComplete(TimerID.WallCoyoteTime)
    if not isCoyoteTimeWindowOpen or not playerInput:HasBufferedJump() then
        return false
    end

    playerInput:ConsumeJumpBuffer()
    stateMachine:ChangeState(MovementStateID.Jump)
    return true
end

local function attemptExitFreefallState(stateMachine: StateMachine): boolean
    local successfullyExited = (AirborneBehavior.AttemptExitToIdleState(stateMachine)
        or attemptExitToCoyoteWallJump(stateMachine)
        or AirborneBehavior.AttemptExitToWallSlideState(stateMachine))

    return successfullyExited
end

function FreefallState.OnStep(self: FreefallState, stateMachine: StateMachine, dt: number): ()
    if attemptExitFreefallState(stateMachine) then
        return
    end

    AirborneBehavior.DriveHorizontalMovement(stateMachine.Context)
end

function FreefallState.OnExit(self: FreefallState, stateMachine: StateMachine): ()
    stateMachine.Context.TimerRegistry:Cancel(TimerID.WallCoyoteTime)
end

table.freeze(FreefallState)

return FreefallState
