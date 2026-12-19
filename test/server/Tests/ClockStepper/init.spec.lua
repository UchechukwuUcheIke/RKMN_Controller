--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local ClockStepper = require(ServerScriptService.Server.Gameplay.Enemy.ClockStepper)

const LONGEST_STEP = 0.1
const FRAME = 0.016
const HITCH = 5
const FIRST = "First"
const SECOND = "Second"

local now
local stepped
local stepper

local function makeSteppable(name)
	return {
		Step = function(_, dt)
			table.insert(stepped, { name, dt })
		end,
	}
end

beforeEach(function()
	now = 100
	stepped = {}
	local clock = {
		Now = function()
			return now
		end,
	}
	stepper = ClockStepper.new(clock, { makeSteppable(FIRST), makeSteppable(SECOND) }, LONGEST_STEP)
end)

describe("ClockStepper:Update", function()
	it("steps by how far the clock moved", function()
		now += FRAME

		stepper:Update()

		expect(stepped).toEqual({ { FIRST, FRAME }, { SECOND, FRAME } })
	end)

	it("steps everything in the order it was given", function()
		now += FRAME

		stepper:Update()

		expect(stepped[1][1]).toBe(FIRST)
		expect(stepped[2][1]).toBe(SECOND)
	end)

	it("does not step while the clock is held", function()
		stepper:Update()

		expect(#stepped).toBe(0)
	end)

	it("steps only the time since the last update", function()
		now += FRAME
		stepper:Update()
		stepped = {}
		now += FRAME
		stepper:Update()

		expect(stepped).toEqual({ { FIRST, FRAME }, { SECOND, FRAME } })
	end)

	it("steps a hitch as the longest step", function()
		now += HITCH

		stepper:Update()

		expect(stepped).toEqual({ { FIRST, LONGEST_STEP }, { SECOND, LONGEST_STEP } })
	end)
end)
