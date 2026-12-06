--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local PausableClock = require(ServerScriptService.Server.Core.PausableClock)
local PauseRequestRelay = require(ServerScriptService.Server.Gameplay.Pause.PauseRequestRelay)

local PLAYER = {}

local function makeRelay()
	local clock = PausableClock.new()
	local setPausedPacket = {}
	PauseRequestRelay.Setup(clock, setPausedPacket)

	local function requestPaused(shouldPause)
		return setPausedPacket.OnServerInvoke(PLAYER, shouldPause)
	end
	return clock, requestPaused
end

describe("PauseRequestRelay", function()
	it("pauses the clock and replies that it is paused", function()
		local clock, requestPaused = makeRelay()

		expect(requestPaused(true)).toBe(true)
		expect(clock:IsPaused()).toBe(true)
	end)

	it("resumes the clock and replies that it is not paused", function()
		local clock, requestPaused = makeRelay()
		requestPaused(true)

		expect(requestPaused(false)).toBe(false)
		expect(clock:IsPaused()).toBe(false)
	end)

	it("stays paused when asked to pause twice", function()
		local _, requestPaused = makeRelay()
		requestPaused(true)

		expect(requestPaused(true)).toBe(true)
	end)
end)
