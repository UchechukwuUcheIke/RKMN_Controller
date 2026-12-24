--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local DebugStep = require(ReplicatedStorage.Debug.DebugStep)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)

local function makeRequester(isPaused)
	local loop = SimulationLoop.new()
	loop:SetPaused(isPaused)
	local stepDts = {}
	loop:AddStep(function(dt)
		table.insert(stepDts, dt)
	end)
	local packet = { Asks = 0, Reply = true }
	function packet:Fire()
		self.Asks += 1
		return self.Reply
	end
	local debugInput = { OnStepForward = Signal.new() }
	return StepRequester.new(loop, packet, debugInput), packet, stepDts, debugInput
end

describe("StepRequester", function()
	it("steps the loop once the server has stepped", function()
		local requester, _, stepDts = makeRequester(true)

		requester:RequestStep()

		expect(stepDts).toEqual({ DebugStep.Duration })
	end)

	it("asks for a step when the step key is pressed", function()
		local _, _, stepDts, debugInput = makeRequester(true)

		debugInput.OnStepForward:Fire()

		expect(stepDts).toEqual({ DebugStep.Duration })
	end)

	it("does not step when the server refused", function()
		local requester, packet, stepDts = makeRequester(true)
		packet.Reply = false

		requester:RequestStep()

		expect(stepDts).toEqual({})
	end)

	it("does not step when the server never answered", function()
		local requester, packet, stepDts = makeRequester(true)
		packet.Reply = nil

		requester:RequestStep()

		expect(stepDts).toEqual({})
	end)

	it("does not even ask while the game is running", function()
		local requester, packet = makeRequester(false)

		requester:RequestStep()

		expect(packet.Asks).toBe(0)
	end)
end)
