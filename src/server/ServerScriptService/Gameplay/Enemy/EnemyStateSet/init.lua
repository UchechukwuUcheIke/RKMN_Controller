--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Gameplay.RKMNController.BaseState)

type BaseState = BaseState.BaseState

local EnemyStateSet = {}

export type EnemyStateSet = {
	InitialStateId: string,
	States: { [string]: BaseState },
}

function EnemyStateSet.new(initialStateId: string, states: { [string]: BaseState }): EnemyStateSet
	assert(states[initialStateId], `EnemyStateSet starts in {initialStateId}, which it does not have`)

	local stateSet: EnemyStateSet = {
		InitialStateId = initialStateId,
		States = table.freeze(table.clone(states)),
	}

	return table.freeze(stateSet)
end

return EnemyStateSet
