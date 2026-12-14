--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)

type Checkpoint = Checkpoint.Checkpoint

local CheckpointRegistry: { Checkpoint } = {}

return table.freeze(CheckpointRegistry)
