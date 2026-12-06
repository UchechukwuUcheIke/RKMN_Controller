--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local TimerRegistry = require(ReplicatedStorage.Gameplay.RKMNController.TimerRegistry)
local InputMapper = require(ReplicatedStorage.Gameplay.Input.PlayerInput.InputMapper)
local InputActionMerger = require(ReplicatedStorage.Gameplay.Input.PlayerInput.InputActionMerger)
local HardwareInputSource = require(ReplicatedStorage.Gameplay.Input.PlayerInput.HardwareInputSource)
local VirtualButtonInputSource = require(ReplicatedStorage.Gameplay.Input.PlayerInput.VirtualButtonInputSource)
local KeyboardSchemes = require(ReplicatedStorage.Gameplay.Input.PlayerInput.KeyboardSchemes)
local PlayerInputFacade = require(ReplicatedStorage.Gameplay.Input.PlayerInput.PlayerInputFacade)

-- Real keyboard state can't be driven from a test, so actions are fed through the merger's signals.
local function makeFacade()
	local timer = TimerRegistry.new()
	local mapper = InputMapper.new()
	mapper:LoadControlScheme(KeyboardSchemes.Standard)
	local observer = InputActionMerger.new(
		HardwareInputSource.new(mapper, game:GetService("UserInputService")),
		VirtualButtonInputSource.new()
	)
	local facade = PlayerInputFacade.new(timer, observer)

	local events = { jump = 0, dash = 0, pressed = 0, released = 0 }
	facade.OnJumpPressed:Connect(function() events.jump += 1 end)
	facade.OnDashPressed:Connect(function() events.dash += 1 end)
	facade.OnTriggerPressed:Connect(function() events.pressed += 1 end)
	facade.OnTriggerReleased:Connect(function() events.released += 1 end)

	local function press(action)
		facade._inputActionMerger.OnActionBegan:Fire(action)
	end
	local function release(action)
		facade._inputActionMerger.OnActionEnded:Fire(action)
	end

	return facade, timer, events, press, release
end

describe("PlayerInputFacade", function()
	it("ignores input until enabled", function()
		local facade, _, events, press = makeFacade()

		press("Jump")
		press("Dash")
		press("Shoot")

		expect(events).toEqual({ jump = 0, dash = 0, pressed = 0, released = 0 })
		expect(facade:HasBufferedJump()).toBe(false)
	end)

	it("announces a menu press whether or not gameplay input is enabled", function()
		local facade, _, _, press = makeFacade()
		local menuPresses = 0
		facade.OnMenuPressed:Connect(function()
			menuPresses += 1
		end)

		press("Menu")
		facade:SetEnabled(true)
		press("Menu")

		expect(menuPresses).toBe(2)
	end)

	it("buffers and announces a jump press", function()
		local facade, _, events, press = makeFacade()
		facade:SetEnabled(true)

		press("Jump")

		expect(events.jump).toBe(1)
		expect(facade:HasBufferedJump()).toBe(true)
		expect(facade:HasBufferedDash()).toBe(false)
	end)

	it("lets a buffered jump expire and be consumed", function()
		local facade, timer, _, press = makeFacade()
		facade:SetEnabled(true)

		press("Jump")
		timer:Step(0.2)
		expect(facade:HasBufferedJump()).toBe(false)

		press("Dash")
		facade:ConsumeDashBuffer()
		expect(facade:HasBufferedDash()).toBe(false)
	end)

	it("reports trigger presses and releases", function()
		local facade, _, events, press, release = makeFacade()
		facade:SetEnabled(true)

		press("Shoot")
		release("Shoot")

		expect(events.pressed).toBe(1)
		expect(events.released).toBe(1)
	end)

	it("releases a held trigger when disabled", function()
		local facade, _, events, press = makeFacade()
		facade:SetEnabled(true)

		press("Shoot")
		facade:SetEnabled(false)

		expect(events.released).toBe(1)
	end)

	it("does not report a release for a press it never saw", function()
		local facade, _, events, press, release = makeFacade()

		press("Shoot")
		facade:SetEnabled(true)
		release("Shoot")

		expect(events.released).toBe(0)
	end)

	it("reports a single release when disabling after the trigger was already released", function()
		local facade, _, events, press, release = makeFacade()
		facade:SetEnabled(true)

		press("Shoot")
		release("Shoot")
		facade:SetEnabled(false)

		expect(events.released).toBe(1)
	end)

	it("clears buffers, direction and held state when disabled", function()
		local facade, _, _, press = makeFacade()
		facade:SetEnabled(true)
		press("Jump")
		press("Dash")

		facade:SetEnabled(false)

		expect(facade:HasBufferedJump()).toBe(false)
		expect(facade:HasBufferedDash()).toBe(false)
		expect(facade:GetMoveDirection()).toBe(Direction.None)
		expect(facade:IsHoldingJump()).toBe(false)
		expect(facade:IsCharging()).toBe(false)
	end)

	it("ignores gameplay presses while suspended, then listens again on resume", function()
		local facade, _, events, press = makeFacade()
		facade:SetEnabled(true)

		facade:SuspendGameplayInput()
		press("Jump")
		expect(events.jump).toBe(0)

		facade:ResumeGameplayInput()
		press("Jump")
		expect(events.jump).toBe(1)
	end)

	it("clears buffers, direction and held state when suspended", function()
		local facade, _, events, press = makeFacade()
		facade:SetEnabled(true)
		press("Jump")
		press("Shoot")

		facade:SuspendGameplayInput()

		expect(facade:HasBufferedJump()).toBe(false)
		expect(facade:GetMoveDirection()).toBe(Direction.None)
		expect(facade:IsHoldingJump()).toBe(false)
		expect(facade:IsCharging()).toBe(false)
		expect(events.released).toBe(1)
	end)

	it("keeps gameplay off after resume when the game has disabled it", function()
		local facade, _, events, press = makeFacade()
		facade:SetEnabled(true)

		facade:SuspendGameplayInput()
		facade:SetEnabled(false)
		facade:ResumeGameplayInput()
		press("Jump")

		expect(events.jump).toBe(0)
	end)

	it("keeps gameplay off when the game re-enables it while suspended", function()
		local facade, _, events, press = makeFacade()

		facade:SuspendGameplayInput()
		facade:SetEnabled(true)
		press("Jump")

		expect(events.jump).toBe(0)
	end)

	it("announces a menu press while gameplay input is suspended", function()
		local facade, _, _, press = makeFacade()
		local menuPresses = 0
		facade.OnMenuPressed:Connect(function()
			menuPresses += 1
		end)

		facade:SuspendGameplayInput()
		press("Menu")

		expect(menuPresses).toBe(1)
	end)

	it("does not announce a menu press while the menu key is disabled", function()
		local facade, _, _, press = makeFacade()
		local menuPresses = 0
		facade.OnMenuPressed:Connect(function()
			menuPresses += 1
		end)

		facade:DisableMenuKey()
		press("Menu")
		expect(menuPresses).toBe(0)

		facade:EnableMenuKey()
		press("Menu")
		expect(menuPresses).toBe(1)
	end)

	it("stops reacting once destroyed", function()
		local facade, _, events = makeFacade()
		facade:SetEnabled(true)
		local observer = facade._inputActionMerger

		facade:Destroy()
		observer.OnActionBegan:Fire("Jump")

		expect(events.jump).toBe(0)
	end)
end)
