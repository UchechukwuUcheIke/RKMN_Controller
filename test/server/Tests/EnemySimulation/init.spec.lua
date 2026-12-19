--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local EnemySimulation = require(ServerScriptService.Server.Gameplay.Enemy.EnemySimulation)

const STEP = 0.1

local simulation
local steps

local function makeController(onUpdate)
	return {
		Update = function(self, dt)
			table.insert(steps, { self, dt })
			if onUpdate then
				onUpdate()
			end
		end,
	}
end

beforeEach(function()
	steps = {}
	simulation = EnemySimulation.new()
end)

describe("EnemySimulation:Step", function()
	it("updates every registered controller by the time passed", function()
		local first = makeController()
		local second = makeController()
		simulation:Register(first)
		simulation:Register(second)

		simulation:Step(STEP)

		expect(steps).toEqual({ { first, STEP }, { second, STEP } })
	end)

	it("stops updating a controller once it is unregistered", function()
		local controller = makeController()
		simulation:Register(controller)
		simulation:Unregister(controller)

		simulation:Step(STEP)

		expect(#steps).toBe(0)
	end)

	it("skips a controller that was unregistered earlier in the same step", function()
		local later = makeController()
		local earlier = makeController(function()
			simulation:Unregister(later)
		end)
		simulation:Register(earlier)
		simulation:Register(later)

		simulation:Step(STEP)

		expect(#steps).toBe(1)
		expect(steps[1][1]).toBe(earlier)
	end)

	it("refuses to register one controller twice", function()
		local controller = makeController()
		simulation:Register(controller)

		expect(function()
			simulation:Register(controller)
		end).toThrow()
	end)
end)

describe("EnemySimulation:FindControllerFor", function()
	it("finds the controller running the entity", function()
		local entity = {}
		local controller = makeController()
		controller.Entity = entity
		simulation:Register(makeController())
		simulation:Register(controller)

		expect(simulation:FindControllerFor(entity)).toBe(controller)
	end)

	it("finds nothing for an entity no controller runs", function()
		simulation:Register(makeController())

		expect(simulation:FindControllerFor({})).toBeNil()
	end)
end)
