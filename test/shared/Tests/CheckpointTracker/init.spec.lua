--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local RespawnFolder = ReplicatedStorage.Gameplay.Respawn
local Checkpoint = require(RespawnFolder.Checkpoint)
local CheckpointTracker = require(RespawnFolder.CheckpointTracker)

local FIRST = Checkpoint.new(10, Vector3.new(11, 5, 0))
local SECOND = Checkpoint.new(20, Vector3.new(21, 5, 0))

describe("CheckpointTracker", function()
	local tracker

	beforeEach(function()
		tracker = CheckpointTracker.new({ FIRST, SECOND })
	end)

	it("should have no respawn position before a checkpoint is reached", function()
		expect(tracker:GetRespawnPosition()).toBeNil()
	end)

	it("should respawn at the reached checkpoint", function()
		tracker:UpdateFurthestCheckpoint(FIRST)

		expect(tracker:GetRespawnPosition()).toEqual(FIRST.RespawnPosition)
	end)

	it("should move on to a later checkpoint", function()
		tracker:UpdateFurthestCheckpoint(FIRST)
		tracker:UpdateFurthestCheckpoint(SECOND)

		expect(tracker:GetRespawnPosition()).toEqual(SECOND.RespawnPosition)
	end)

	it("should keep the later checkpoint when an earlier one is crossed again", function()
		tracker:UpdateFurthestCheckpoint(SECOND)
		tracker:UpdateFurthestCheckpoint(FIRST)

		expect(tracker:GetRespawnPosition()).toEqual(SECOND.RespawnPosition)
	end)

	it("should have no respawn position after forgetting the reached checkpoints", function()
		tracker:UpdateFurthestCheckpoint(SECOND)

		tracker:ForgetReachedCheckpoints()

		expect(tracker:GetRespawnPosition()).toBeNil()
	end)

	it("should reject a checkpoint it was not given", function()
		local stranger = Checkpoint.new(30, Vector3.zero)

		expect(function()
			tracker:UpdateFurthestCheckpoint(stranger)
		end).toThrow()
	end)
end)
