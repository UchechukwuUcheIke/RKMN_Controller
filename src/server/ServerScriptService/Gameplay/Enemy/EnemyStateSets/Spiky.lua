--!strict
local EnemyStateSet = require(script.Parent.Parent.EnemyStateSet)
local RollState = require(script.Parent.Parent.EnemyStates.Spiky.RollState)

const ROLL_SPEED = 8

return EnemyStateSet.new(RollState.StateId, {
	[RollState.StateId] = RollState.new({ Speed = ROLL_SPEED }),
})
