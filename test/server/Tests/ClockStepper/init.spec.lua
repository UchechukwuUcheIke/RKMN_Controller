--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local ClockStepper = require(ServerScriptService.Server.Gameplay.Enemy.ClockStepper)

const LONGEST_STEP = 0.1
const FRAME = 0.016
const HITCH = 5

local now
local stepped
local stepper

beforeEach(function()
	now = 100
	stepped = {}
	local clock = {
		Now = function()
			return now
		end,
	}
	local simulation = {
		Step = function(_, dt)
			table.insert(stepped, dt)
		end,
	}
	stepper = ClockStepper.new(clock, simulation, LONGEST_STEP)
end)

describe("ClockStepper:Update", function()
	it("steps by how far the clock moved", function()
		now += FRAME

		stepper:Update()

		expect(stepped).toEqual({ FRAME })
	end)

	it("does not step while the clock is held", function()
		stepper:Update()

		expect(#stepped).toBe(0)
	end)

	it("steps only the time since the last update", function()
		now += FRAME
		stepper:Update()
		now += FRAME
		stepper:Update()

		expect(stepped).toEqual({ FRAME, FRAME })
	end)

	it("steps a hitch as the longest step", function()
		now += HITCH

		stepper:Update()

		expect(stepped).toEqual({ LONGEST_STEP })
	end)
end)
