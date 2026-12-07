--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local PlayerInputFolder = ReplicatedStorage.Gameplay.Input.PlayerInput
local DoubleTapDetector = require(PlayerInputFolder.DoubleTapDetector)
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local TimerRegistry = require(RKMNControllerFolder.TimerRegistry)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)

local WINDOW = MovementConfig.DoubleTapWindow

local function makeDetector()
	local timerRegistry = TimerRegistry.new()
	return DoubleTapDetector.new(timerRegistry), timerRegistry
end

describe("DoubleTapDetector", function()
	it("does not fire on the first tap", function()
		local detector = makeDetector()

		expect(detector:RegisterTap("Right")).toBe(false)
	end)

	it("fires on a second tap of the same action inside the window", function()
		local detector, timerRegistry = makeDetector()
		detector:RegisterTap("Right")
		timerRegistry:Step(WINDOW - 0.05)

		expect(detector:RegisterTap("Right")).toBe(true)
	end)

	it("does not fire once the window has expired", function()
		local detector, timerRegistry = makeDetector()
		detector:RegisterTap("Right")
		timerRegistry:Step(WINDOW + 0.01)

		expect(detector:RegisterTap("Right")).toBe(false)
	end)

	it("does not fire for a different action", function()
		local detector = makeDetector()
		detector:RegisterTap("Left")

		expect(detector:RegisterTap("Right")).toBe(false)
	end)

	it("needs two fresh taps after firing", function()
		local detector = makeDetector()
		detector:RegisterTap("Right")
		detector:RegisterTap("Right")

		expect(detector:RegisterTap("Right")).toBe(false)
	end)

	it("forgets the first tap after a reset", function()
		local detector = makeDetector()
		detector:RegisterTap("Right")
		detector:Reset()

		expect(detector:RegisterTap("Right")).toBe(false)
	end)
end)
