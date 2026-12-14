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
local DeathPenalty = require(RespawnFolder.DeathPenalty)
local LifeCounter = require(RespawnFolder.LifeCounter)

const STARTING_LIVES = 2
local CHECKPOINT = Checkpoint.new(10, Vector3.new(11, 5, 0))

describe("DeathPenalty", function()
	local lifeCounter
	local checkpointTracker
	local deathPenalty

	beforeEach(function()
		lifeCounter = LifeCounter.new(STARTING_LIVES)
		checkpointTracker = CheckpointTracker.new({ CHECKPOINT })
		checkpointTracker:UpdateFurthestCheckpoint(CHECKPOINT)
		deathPenalty = DeathPenalty.new(lifeCounter, checkpointTracker)
	end)

	it("should take a life and keep the checkpoint while lives remain", function()
		expect(deathPenalty:TakeLifeForDeath()).toBe(false)

		expect(lifeCounter:GetRemainingLives()).toBe(STARTING_LIVES - 1)
		expect(checkpointTracker:GetRespawnPosition()).toEqual(CHECKPOINT.RespawnPosition)
	end)

	it("should restart the stage with full lives when the last life is lost", function()
		for _ = 1, STARTING_LIVES - 1 do
			deathPenalty:TakeLifeForDeath()
		end

		expect(deathPenalty:TakeLifeForDeath()).toBe(true)

		expect(lifeCounter:GetRemainingLives()).toBe(STARTING_LIVES)
		expect(checkpointTracker:GetRespawnPosition()).toBeNil()
	end)
end)
