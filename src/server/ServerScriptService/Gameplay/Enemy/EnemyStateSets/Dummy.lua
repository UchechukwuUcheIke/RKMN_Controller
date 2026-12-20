--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseState = require(ReplicatedStorage.Core.BaseState)
local EnemyStateSet = require(script.Parent.Parent.EnemyStateSet)

const IDLE = "Idle"

return EnemyStateSet.new(IDLE, {
	[IDLE] = BaseState.new(IDLE),
})
