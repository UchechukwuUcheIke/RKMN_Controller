--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local ScreenPauser = require(ReplicatedStorage.Gameplay.Pause.ScreenPauser)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makeScreen()
	local screen = { Open = false, IsOpenChanged = Signal.new() }
	function screen:IsOpen()
		return self.Open
	end
	function screen:SetOpen(isOpen)
		self.Open = isOpen
		self.IsOpenChanged:Fire(isOpen)
	end
	return screen
end

local function makeFixture(startPaused)
	local screens = { makeScreen(), makeScreen() }
	local requests = {}
	local pauseRequester = {
		Paused = startPaused or false,
		IsPaused = function(self)
			return self.Paused
		end,
		RequestPaused = function(self, isPaused)
			table.insert(requests, isPaused)
			self.Paused = isPaused
		end,
	}
	local queue = {}
	local function defer(callback)
		table.insert(queue, callback)
	end
	local function flush()
		local pending = queue
		queue = {}
		for _, callback in pending do
			callback()
		end
	end
	local pauser = ScreenPauser.new(screens, pauseRequester, defer)

	return pauser, screens, requests, flush
end

describe("ScreenPauser", function()
	it("pauses when a screen opens and resumes when it closes", function()
		local _, screens, requests, flush = makeFixture()

		screens[1]:SetOpen(true)
		flush()
		screens[1]:SetOpen(false)
		flush()

		expect(requests).toEqual({ true, false })
	end)

	it("stays paused while switching from one screen to another", function()
		local _, screens, requests, flush = makeFixture()
		screens[1]:SetOpen(true)
		flush()

		screens[1]:SetOpen(false)
		screens[2]:SetOpen(true)
		flush()

		expect(requests).toEqual({ true })
	end)

	it("does not resume a pause it did not start", function()
		local _, screens, requests, flush = makeFixture(true)

		screens[1]:SetOpen(true)
		flush()
		screens[1]:SetOpen(false)
		flush()

		expect(requests).toEqual({})
	end)

	it("only acts once for several changes in one frame", function()
		local _, screens, requests, flush = makeFixture()

		screens[1]:SetOpen(true)
		screens[1]:SetOpen(false)
		screens[2]:SetOpen(true)
		flush()

		expect(requests).toEqual({ true })
	end)

	it("resumes a pause it started when destroyed", function()
		local pauser, screens, requests, flush = makeFixture()
		screens[1]:SetOpen(true)
		flush()

		pauser:Destroy()

		expect(requests).toEqual({ true, false })
	end)

	it("does nothing after it is destroyed", function()
		local pauser, screens, requests, flush = makeFixture()

		screens[1]:SetOpen(true)
		pauser:Destroy()
		flush()

		expect(requests).toEqual({})
	end)
end)
