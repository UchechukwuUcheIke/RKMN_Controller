--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local LifeCounter = require(ReplicatedStorage.Gameplay.Respawn.LifeCounter)

const STARTING_LIVES = 2

describe("LifeCounter", function()
	local lifeCounter

	beforeEach(function()
		lifeCounter = LifeCounter.new(STARTING_LIVES)
	end)

	local function loseEveryLife()
		for _ = 1, STARTING_LIVES do
			lifeCounter:LoseOneLife()
		end
	end

	it("should start with every life remaining", function()
		expect(lifeCounter:GetRemainingLives()).toBe(STARTING_LIVES)
		expect(lifeCounter:HasNoLivesRemaining()).toBe(false)
	end)

	it("should lose one life at a time", function()
		lifeCounter:LoseOneLife()

		expect(lifeCounter:GetRemainingLives()).toBe(STARTING_LIVES - 1)
	end)

	it("should have no lives remaining once every life is lost", function()
		loseEveryLife()

		expect(lifeCounter:HasNoLivesRemaining()).toBe(true)
	end)

	it("should not count below zero", function()
		loseEveryLife()

		lifeCounter:LoseOneLife()

		expect(lifeCounter:GetRemainingLives()).toBe(0)
	end)

	it("should refill to the starting number", function()
		loseEveryLife()

		lifeCounter:RefillLives()

		expect(lifeCounter:GetRemainingLives()).toBe(STARTING_LIVES)
	end)
end)
