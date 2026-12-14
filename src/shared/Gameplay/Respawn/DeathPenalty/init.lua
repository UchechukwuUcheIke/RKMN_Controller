--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RespawnFolder = ReplicatedStorage.Gameplay.Respawn
local CheckpointTracker = require(RespawnFolder.CheckpointTracker)
local LifeCounter = require(RespawnFolder.LifeCounter)

type CheckpointTracker = CheckpointTracker.CheckpointTracker
type LifeCounter = LifeCounter.LifeCounter

local DeathPenalty = {}
DeathPenalty.__index = DeathPenalty

type DeathPenaltyData = {
	_lifeCounter: LifeCounter,
	_checkpointTracker: CheckpointTracker,
}

type DeathPenaltyPrototype = typeof(DeathPenalty)

export type DeathPenalty = typeof(setmetatable(
	{} :: DeathPenaltyData,
	{} :: DeathPenaltyPrototype
))

function DeathPenalty.new(lifeCounter: LifeCounter, checkpointTracker: CheckpointTracker): DeathPenalty
	local data: DeathPenaltyData = {
		_lifeCounter = lifeCounter,
		_checkpointTracker = checkpointTracker,
	}

	return setmetatable(data, DeathPenalty)
end

function DeathPenalty._restartStage(self: DeathPenalty): ()
	self._lifeCounter:RefillLives()
	self._checkpointTracker:ForgetReachedCheckpoints()
end

-- Returns whether that was the last life, which restarts the stage.
function DeathPenalty.TakeLifeForDeath(self: DeathPenalty): boolean
	self._lifeCounter:LoseOneLife()
	local isGameOver = self._lifeCounter:HasNoLivesRemaining()
	if isGameOver then
		self:_restartStage()
	end

	return isGameOver
end

return DeathPenalty
