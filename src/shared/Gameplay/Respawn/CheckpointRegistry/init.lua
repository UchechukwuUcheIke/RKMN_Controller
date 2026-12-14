--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)

type Checkpoint = Checkpoint.Checkpoint

local CheckpointRegistry: { Checkpoint } = {
	Checkpoint.new(40, Vector3.new(42, 10, 0)),
}

return table.freeze(CheckpointRegistry)
