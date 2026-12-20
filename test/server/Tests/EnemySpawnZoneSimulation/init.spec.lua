--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EnemySpawnZoneSimulation = require(ServerScriptService.Server.Gameplay.Enemy.EnemySpawnZoneSimulation)

const STEP = 0.1

local simulation
local updated

local function makeZone()
	local zone = {}
	function zone.Update(self)
		table.insert(updated, self)
	end
	return zone
end

beforeEach(function()
	updated = {}
	simulation = EnemySpawnZoneSimulation.new()
end)

describe("EnemySpawnZoneSimulation:Step", function()
	it("updates every registered zone", function()
		local first = makeZone()
		local second = makeZone()
		simulation:Register(first)
		simulation:Register(second)

		simulation:Step(STEP)

		expect(updated).toEqual({ first, second })
	end)

	it("updates a zone again on every step", function()
		local zone = makeZone()
		simulation:Register(zone)

		simulation:Step(STEP)
		simulation:Step(STEP)

		expect(#updated).toBe(2)
	end)

	it("does nothing with no zones", function()
		simulation:Step(STEP)

		expect(#updated).toBe(0)
	end)

	it("stops updating a zone once it is unregistered", function()
		local kept = makeZone()
		local removed = makeZone()
		simulation:Register(kept)
		simulation:Register(removed)
		simulation:Unregister(removed)

		simulation:Step(STEP)

		expect(updated).toEqual({ kept })
	end)
end)

describe("EnemySpawnZoneSimulation:Register", function()
	it("refuses the same zone twice", function()
		local zone = makeZone()
		simulation:Register(zone)

		expect(function()
			simulation:Register(zone)
		end).toThrow()
	end)
end)

describe("EnemySpawnZoneSimulation:Unregister", function()
	it("ignores a zone that was never registered", function()
		expect(function()
			simulation:Unregister(makeZone())
		end).never.toThrow()
	end)
end)
