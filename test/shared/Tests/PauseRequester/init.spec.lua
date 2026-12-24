--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

-- Answers a request with whatever the test sets, and records what was asked.
local function makePacket()
	local packet = { Asked = {}, Reply = nil }
	function packet:Fire(isPaused)
		table.insert(self.Asked, isPaused)
		return self.Reply
	end
	return packet
end

local function makeRequester()
	local loop = SimulationLoop.new()
	local packet = makePacket()
	local toggleRequested = Signal.new()
	return PauseRequester.new(loop, packet, toggleRequested), loop, packet, toggleRequested
end

describe("PauseRequester", function()
	it("pauses the loop once the server says it is paused", function()
		local requester, loop, packet = makeRequester()
		packet.Reply = true

		requester:RequestPaused(true)

		expect(packet.Asked).toEqual({ true })
		expect(loop:IsPaused()).toBe(true)
	end)

	it("resumes the loop once the server says it is not paused", function()
		local requester, loop, packet = makeRequester()
		loop:SetPaused(true)
		packet.Reply = false

		requester:RequestPaused(false)

		expect(loop:IsPaused()).toBe(false)
	end)

	it("leaves the loop alone when the server never answers", function()
		local requester, loop, packet = makeRequester()
		packet.Reply = nil

		requester:RequestPaused(true)

		expect(loop:IsPaused()).toBe(false)
	end)

	it("asks for the opposite of the loop's state when toggled", function()
		local requester, loop, packet = makeRequester()
		packet.Reply = true
		requester:Toggle()
		packet.Reply = false
		requester:Toggle()

		expect(packet.Asked).toEqual({ true, false })
		expect(loop:IsPaused()).toBe(false)
	end)

	it("toggles when asked to through the signal", function()
		local _, loop, packet, toggleRequested = makeRequester()
		packet.Reply = true

		toggleRequested:Fire()

		expect(loop:IsPaused()).toBe(true)
	end)

	it("ignores a request made while another is waiting", function()
		local requester, _, packet = makeRequester()
		local release
		function packet:Fire(isPaused)
			table.insert(self.Asked, isPaused)
			release = coroutine.running()
			return coroutine.yield()
		end

		requester:RequestPaused(true)
		requester:RequestPaused(false)
		task.spawn(release, true)

		expect(packet.Asked).toEqual({ true })
	end)
end)
