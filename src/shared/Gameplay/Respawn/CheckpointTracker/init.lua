--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)

type Checkpoint = Checkpoint.Checkpoint

local CheckpointTracker = {}
CheckpointTracker.__index = CheckpointTracker

type CheckpointTrackerData = {
	_checkpoints: { Checkpoint },
	_furthestCheckpointIndex: number,
}

type CheckpointTrackerPrototype = typeof(CheckpointTracker)

export type CheckpointTracker = typeof(setmetatable(
	{} :: CheckpointTrackerData,
	{} :: CheckpointTrackerPrototype
))

function CheckpointTracker.new(checkpoints: { Checkpoint }): CheckpointTracker
	local data: CheckpointTrackerData = {
		_checkpoints = checkpoints,
		_furthestCheckpointIndex = 0,
	}

	return setmetatable(data, CheckpointTracker)
end

function CheckpointTracker.UpdateFurthestCheckpoint(self: CheckpointTracker, checkpoint: Checkpoint): ()
	local index = table.find(self._checkpoints, checkpoint)
	assert(index, "Unknown checkpoint")

	self._furthestCheckpointIndex = math.max(self._furthestCheckpointIndex, index)
end

function CheckpointTracker.ForgetReachedCheckpoints(self: CheckpointTracker): ()
	self._furthestCheckpointIndex = 0
end

function CheckpointTracker.GetRespawnPosition(self: CheckpointTracker): Vector3?
	local checkpoint = self._checkpoints[self._furthestCheckpointIndex]

	return if checkpoint then checkpoint.RespawnPosition else nil
end

return CheckpointTracker
