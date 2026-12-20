--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EnemyIdMint = require(ServerScriptService.Server.Gameplay.Enemy.EnemyIdMint)

const FIRST_ID = -1000

describe("EnemyIdMint:MintId", function()
	local mint

	beforeEach(function()
		mint = EnemyIdMint.new(FIRST_ID)
	end)

	it("starts at the first id", function()
		expect(mint:MintId()).toBe(FIRST_ID)
	end)

	it("counts down so no id repeats", function()
		local first = mint:MintId()
		local second = mint:MintId()

		expect(second).toBe(first - 1)
	end)
end)
