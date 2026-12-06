--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local DebugStep = require(ReplicatedStorage.Debug.DebugStep)
local PausableClock = require(ServerScriptService.Server.Core.PausableClock)
local StepRequestRelay = require(ServerScriptService.Server.Debug.StepRequestRelay)

local PLAYER = {}

local function makeRelay()
	local clock = PausableClock.new(function()
		return 100
	end)
	local stepPacket = {}
	StepRequestRelay.Setup(clock, stepPacket)

	local function requestStep()
		return stepPacket.OnServerInvoke(PLAYER)
	end
	return clock, requestStep
end

describe("StepRequestRelay", function()
	it("advances a paused clock by one step", function()
		local clock, requestStep = makeRelay()
		clock:Pause()

		expect(requestStep()).toBe(true)
		expect(clock:Now()).toBeCloseTo(100 + DebugStep.Duration)
	end)

	it("refuses to step while running", function()
		local _, requestStep = makeRelay()

		expect(requestStep()).toBe(false)
	end)
end)
