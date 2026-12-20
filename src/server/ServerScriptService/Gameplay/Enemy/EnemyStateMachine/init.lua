--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Core.BaseState)
local StateMachine = require(ReplicatedStorage.Core.StateMachine)

type BaseState = BaseState.BaseState
type StateMachine = StateMachine.StateMachine

local EnemyStateMachine = setmetatable({}, { __index = StateMachine })
EnemyStateMachine.__index = EnemyStateMachine

export type EnemyStateMachine = StateMachine

function EnemyStateMachine.new(
	context: any,
	states: { [string]: BaseState },
	initialStateId: string
): EnemyStateMachine
	local machine = StateMachine.new(context) :: EnemyStateMachine
	setmetatable(machine :: any, EnemyStateMachine)
	machine:SetStates(table.clone(states))
	machine:ChangeState(initialStateId)

	return machine
end

table.freeze(EnemyStateMachine)

return EnemyStateMachine
