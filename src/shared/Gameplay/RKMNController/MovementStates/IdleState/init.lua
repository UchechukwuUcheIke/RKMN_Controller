local RKMNControllerFolder = script.Parent.Parent
local BaseState = require(game:GetService("ReplicatedStorage").Core.BaseState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local StateMachine = require(game:GetService("ReplicatedStorage").Core.StateMachine)
local Direction = require(game:GetService("ReplicatedStorage").Core.Data.Direction)
local GroundedBehavior = require(script.Parent.GroundedBehavior)

local IdleState = setmetatable({}, BaseState)
IdleState.__index = IdleState

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine
export type IdleState = BaseState

function IdleState.new(): IdleState
    local base = BaseState.new(MovementStateID.Idle) :: BaseState
    local self = setmetatable(base, IdleState)
    return self :: IdleState
end

local function attemptExitToWalkState(stateMachine: StateMachine): ()
    local moveDirection = stateMachine.Context.PlayerInput:GetMoveDirection()
    local isPlayerMoving = moveDirection ~= Direction.None
    if isPlayerMoving then
        stateMachine:ChangeState(MovementStateID.Walk)
    end
end

function IdleState.OnStep(self: IdleState, stateMachine: StateMachine, dt: number): ()
    if GroundedBehavior.AttemptExitToNonGroundedState(stateMachine) then
        return
    end

    GroundedBehavior.DrivePlayerMovement(stateMachine.Context)
    attemptExitToWalkState(stateMachine)
end

table.freeze(IdleState)

return IdleState
