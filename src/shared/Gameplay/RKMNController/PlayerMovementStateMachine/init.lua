--!strict
local ParentDirectory = script.Parent
local StateMachine = require(game:GetService("ReplicatedStorage").Core.StateMachine)
local BaseState = require(game:GetService("ReplicatedStorage").Core.BaseState)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StateMachineContext = require(ParentDirectory.StateMachineContext)
local Signal = require(ReplicatedStorage:WaitForChild("DevPackages"):WaitForChild("goodsignal"))
local MovementStateID = require(ParentDirectory.MovementStateIDs)
local MovementStateRegistry = require(ParentDirectory.MovementStateRegistry)


local PlayerMovementStateMachine = setmetatable({}, { __index = StateMachine })
PlayerMovementStateMachine.__index = PlayerMovementStateMachine

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine
type Signal = typeof(Signal)
type StateMachineContext = StateMachineContext.StateMachineContext
type MovementStateID = MovementStateID.MovementStateID

export type PlayerMovementStateMachine = StateMachine

function PlayerMovementStateMachine.new(context: StateMachineContext): PlayerMovementStateMachine	
	assert(context)
	assert(context.CollisionQuery)
	local self = StateMachine.new(context) :: PlayerMovementStateMachine
	setmetatable(self, PlayerMovementStateMachine)
	self:SetStates(MovementStateRegistry)

	self:ChangeState(MovementStateID.Idle)
	
	return self
end

function PlayerMovementStateMachine.Destroy(self: PlayerMovementStateMachine): ()
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end

	StateMachine.Destroy(self)
end

table.freeze(PlayerMovementStateMachine)

return PlayerMovementStateMachine
