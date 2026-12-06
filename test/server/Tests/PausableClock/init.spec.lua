--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local PausableClock = require(ServerScriptService.Server.Core.PausableClock)

local function makeClock()
	local sourceTime = 100
	local clock = PausableClock.new(function()
		return sourceTime
	end)
	local function passRealTime(seconds)
		sourceTime += seconds
	end
	return clock, passRealTime
end

describe("PausableClock", function()
	it("follows its source while running", function()
		local clock, passRealTime = makeClock()

		passRealTime(5)

		expect(clock:Now()).toBe(105)
		expect(clock:IsPaused()).toBe(false)
	end)

	it("holds its time while paused", function()
		local clock, passRealTime = makeClock()

		clock:Pause()
		passRealTime(5)

		expect(clock:Now()).toBe(100)
		expect(clock:IsPaused()).toBe(true)
	end)

	it("resumes from where it froze without jumping", function()
		local clock, passRealTime = makeClock()

		clock:Pause()
		passRealTime(5)
		clock:Resume()
		passRealTime(2)

		expect(clock:Now()).toBe(102)
	end)

	it("keeps the frozen time when paused again", function()
		local clock, passRealTime = makeClock()

		clock:Pause()
		passRealTime(5)
		clock:Pause()

		expect(clock:Now()).toBe(100)
	end)

	it("ignores a resume while running", function()
		local clock, passRealTime = makeClock()

		passRealTime(5)
		clock:Resume()

		expect(clock:Now()).toBe(105)
	end)

	it("moves forward by hand while paused, and keeps that time on resume", function()
		local clock, passRealTime = makeClock()

		clock:Pause()
		clock:Advance(0.25)
		passRealTime(5)
		clock:Resume()

		expect(clock:Now()).toBe(100.25)
	end)

	it("refuses to be advanced while running", function()
		local clock = makeClock()

		expect(function()
			clock:Advance(0.25)
		end).toThrow("only be advanced while paused")
	end)

	it("refuses to go backwards", function()
		local clock = makeClock()
		clock:Pause()

		expect(function()
			clock:Advance(-1)
		end).toThrow("cannot go backwards")
	end)
end)
