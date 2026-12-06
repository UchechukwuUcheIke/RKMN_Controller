--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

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
	return StepRequester.new(loop, packet), packet, stepDts
end

describe("StepRequester", function()
	it("steps the loop once the server has stepped", function()
		local requester, _, stepDts = makeRequester(true)

		requester:RequestStep()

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
