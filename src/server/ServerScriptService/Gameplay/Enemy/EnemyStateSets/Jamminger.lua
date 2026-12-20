--!strict
local EnemyStateSet = require(script.Parent.Parent.EnemyStateSet)
local PatrolState = require(script.Parent.Parent.EnemyStates.Jamminger.PatrolState)

const PATROL_AXIS = Vector3.xAxis
const PATROL_DISTANCE = 20
const PATROL_SPEED = 6

return EnemyStateSet.new(PatrolState.StateId, {
	[PatrolState.StateId] = PatrolState.new({
		Axis = PATROL_AXIS,
		Distance = PATROL_DISTANCE,
		Speed = PATROL_SPEED,
	}),
})
