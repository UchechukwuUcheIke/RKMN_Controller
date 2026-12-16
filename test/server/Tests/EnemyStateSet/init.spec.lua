--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyFolder = ServerScriptService.Server.Gameplay.Enemy
local EnemyStateSet = require(EnemyFolder.EnemyStateSet)
local EnemyTypeIDs = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyTypeIDs)

const FIRST = "First"
const SECOND = "Second"

describe("EnemyStateSet.new", function()
	it("keeps its states and the one it starts in", function()
		local first = { Id = FIRST }
		local second = { Id = SECOND }

		local stateSet = EnemyStateSet.new(SECOND, { [FIRST] = first, [SECOND] = second })

		expect(stateSet.InitialStateId).toBe(SECOND)
		expect(stateSet.States[FIRST]).toBe(first)
		expect(stateSet.States[SECOND]).toBe(second)
	end)

	it("refuses to start in a state it does not have", function()
		expect(function()
			EnemyStateSet.new("Missing", { [FIRST] = { Id = FIRST } })
		end).toThrow()
	end)
end)

describe("EnemyStateSets", function()
	it("has a state set for every enemy type", function()
		for _, enemyType in EnemyTypeIDs do
			local stateSetModule = EnemyFolder.EnemyStateSets:FindFirstChild(enemyType)

			expect(stateSetModule).never.toBeNil()
			expect(require(stateSetModule).InitialStateId).never.toBeNil()
		end
	end)
end)
