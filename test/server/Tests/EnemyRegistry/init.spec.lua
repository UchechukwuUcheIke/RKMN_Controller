--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EnemyRegistry = require(ServerScriptService.Server.Gameplay.Enemy.EnemyRegistry)

const FIRST_ID = -1000
const SECOND_ID = -1001

local function makeEnemy(id)
	return { Id = id }
end

describe("EnemyRegistry", function()
	local registry

	beforeEach(function()
		registry = EnemyRegistry.new()
	end)

	it("finds a registered enemy by its id", function()
		local first = makeEnemy(FIRST_ID)
		local second = makeEnemy(SECOND_ID)
		registry:Register(first)
		registry:Register(second)

		expect(registry:FindById(SECOND_ID)).toBe(second)
		expect(registry:FindById(FIRST_ID)).toBe(first)
	end)

	it("finds nothing for an id nobody registered", function()
		expect(registry:FindById(FIRST_ID)).toBeNil()
	end)

	it("forgets an enemy once it is unregistered", function()
		local enemy = makeEnemy(FIRST_ID)
		registry:Register(enemy)

		registry:Unregister(enemy)

		expect(registry:FindById(FIRST_ID)).toBeNil()
	end)

	it("snapshots every registered enemy", function()
		local first = makeEnemy(FIRST_ID)
		local second = makeEnemy(SECOND_ID)
		registry:Register(first)
		registry:Register(second)

		local enemies = registry:Snapshot()

		expect(enemies[FIRST_ID]).toBe(first)
		expect(enemies[SECOND_ID]).toBe(second)
	end)

	it("snapshots a copy, so unregistering while looping is safe", function()
		local enemy = makeEnemy(FIRST_ID)
		registry:Register(enemy)
		local enemies = registry:Snapshot()

		registry:Unregister(enemy)

		expect(enemies[FIRST_ID]).toBe(enemy)
		expect(registry:Snapshot()[FIRST_ID]).toBeNil()
	end)

	it("refuses two enemies with one id", function()
		registry:Register(makeEnemy(FIRST_ID))

		expect(function()
			registry:Register(makeEnemy(FIRST_ID))
		end).toThrow()
	end)

	it("leaves a newer enemy alone when an older one with the same id is unregistered", function()
		local older = makeEnemy(FIRST_ID)
		registry:Register(older)
		registry:Unregister(older)
		local newer = makeEnemy(FIRST_ID)
		registry:Register(newer)

		registry:Unregister(older)

		expect(registry:FindById(FIRST_ID)).toBe(newer)
	end)
end)
