--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local PlayerInputFacade = require(ReplicatedStorage.Gameplay.Input.PlayerInput.PlayerInputFacade)
local TimerRegistry = require(ReplicatedStorage.Gameplay.RKMNController.TimerRegistry)

local function makeMerger()
	local held = {}
	return {
		held = held,
		OnActionBegan = Signal.new(),
		OnActionEnded = Signal.new(),
		IsActionHeld = function(_, actionName)
			return held[actionName] == true
		end,
	}
end

local function press(merger, actionName)
	merger.held[actionName] = true
	merger.OnActionBegan:Fire(actionName)
end

local function release(merger, actionName)
	merger.held[actionName] = nil
	merger.OnActionEnded:Fire(actionName)
end

local function makeFacade()
	local merger = makeMerger()
	local facade = PlayerInputFacade.new(TimerRegistry.new(), merger)
	facade:SetEnabled(true)
	return facade, merger
end

describe("Double tap dash input", function()
	it("buffers a dash on a double tap", function()
		local facade, merger = makeFacade()
		press(merger, "Right")
		release(merger, "Right")
		press(merger, "Right")

		expect(facade:HasBufferedDash()).toBe(true)
	end)

	it("does not buffer a dash on a single tap", function()
		local facade, merger = makeFacade()
		press(merger, "Right")

		expect(facade:HasBufferedDash()).toBe(false)
	end)

	it("holds the dash trigger while the tapped direction is held", function()
		local facade, merger = makeFacade()
		press(merger, "Right")
		release(merger, "Right")
		press(merger, "Right")

		expect(facade:IsHoldingDashTrigger()).toBe(true)
	end)

	it("releases the dash trigger when the tapped direction is released", function()
		local facade, merger = makeFacade()
		press(merger, "Right")
		release(merger, "Right")
		press(merger, "Right")
		release(merger, "Right")

		expect(facade:IsHoldingDashTrigger()).toBe(false)
	end)

	it("uses the Dash key as the trigger after a Dash key press", function()
		local facade, merger = makeFacade()
		press(merger, "Dash")

		expect(facade:IsHoldingDashTrigger()).toBe(true)
	end)
end)
