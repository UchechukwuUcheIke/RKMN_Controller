--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local BaseState = require(RKMNControllerFolder.BaseState)
local StateMachine = require(RKMNControllerFolder.StateMachine)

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
